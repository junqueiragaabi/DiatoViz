library(ggplot2)

df <- data.frame(
  x = 1:4,
  y = 1,
  sp = c("CPLA", "altg", "Amphora veneta", "BPAX"),
  alpha = c(1, 0.5, 1, 0.3)
)

test_that("geom_diatom_code() draws one image per row", {
  p <- ggplot(df, aes(x, y)) +
    geom_diatom_code(aes(diatom_code = sp, alpha = alpha), height = 0.2, colour = "b/w") +
    scale_alpha_identity()

  grob <- layer_grob(p)[[1]]
  expect_length(grob$children, 4)
  expect_true(all(vapply(grob$children, inherits, logical(1), "rastergrob")))
})

test_that("geom_diatom_code() inserts an empty grob for unknown diatoms", {
  withr_opt <- options(DiatoViz.verbose = FALSE)
  on.exit(options(withr_opt))

  p <- ggplot(data.frame(x = 1:2, y = 1, sp = c("CPLA", "XXXX")), aes(x, y)) +
    geom_diatom_code(aes(diatom_code = sp))

  expect_warning(grob <- layer_grob(p)[[1]])
  expect_s3_class(grob$children[[1]], "rastergrob")
  expect_s3_class(grob$children[[2]], "null")
})

test_that("element_diatom_code() replaces axis labels with silhouettes", {
  el <- element_diatom_code(size = 1)
  expect_true(S7::S7_inherits(el, ggpath::element_path))

  p <- ggplot(df, aes(sp, y)) +
    geom_col() +
    theme(axis.text.x = el)

  # the bottom axis holds one raster image per label
  gt <- ggplotGrob(p)
  axis <- gt$grobs[[which(gt$layout$name == "axis-b")]]
  axis_table <- Filter(function(g) inherits(g, "gtable"), axis$children)[[1]]
  labels <- Filter(function(g) inherits(g, "diatoviz_element"), axis_table$grobs)[[1]]
  expect_length(labels$children, nrow(df))
  expect_true(all(vapply(labels$children, inherits, logical(1), "rastergrob")))
})

test_that("element_diatom_code() ignores 'tag' in the call stack", {
  # ggpath's element_path changes the image size when any calling function
  # contains "tag"; element_diatom_code() must not be affected
  p <- ggplot(df, aes(sp, y)) +
    geom_col() +
    theme(axis.text.x = element_diatom_code(size = 1))

  axis_labels <- function(gt) {
    axis <- gt$grobs[[which(gt$layout$name == "axis-b")]]
    axis_table <- Filter(function(g) inherits(g, "gtable"), axis$children)[[1]]
    Filter(function(g) inherits(g, "diatoviz_element"), axis_table$grobs)[[1]]
  }
  stage_with_tag <- function(p) ggplotGrob(p)

  vp <- axis_labels(stage_with_tag(p))$children[[1]]$vp
  expect_equal(as.numeric(vp$width), 1)
  expect_equal(grid::unitType(vp$width), "npc")
})

test_that("element_diatom_code() survives theme inheritance", {
  # theme_minimal() defines axis.text.x.bottom as element_text; ggplot2 keeps
  # our element only if it has the legacy S3 classes (lost by default in R 4.6)
  el <- element_diatom_code()
  expect_true(inherits(el, "element_text"))
  expect_true(inherits(el, "element"))

  th <- theme_minimal() + theme(axis.text.x = el)
  expect_true(S7::S7_inherits(calc_element("axis.text.x.bottom", th), element_diatom_code))
})
