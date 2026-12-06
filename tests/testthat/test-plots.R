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
  labels <- Filter(function(g) inherits(g, "ggpath_element"), axis_table$grobs)[[1]]
  expect_length(labels$children, nrow(df))
  expect_true(all(vapply(labels$children, inherits, logical(1), "rastergrob")))
})
