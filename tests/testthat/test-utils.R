test_that("valid_diatom_code() returns the sorted unique codes", {
  codes <- valid_diatom_code()
  expect_type(codes, "character")
  expect_length(codes, 89)
  expect_false(is.unsorted(codes))
  expect_null(names(codes))
})

test_that("every valid code has a silhouette", {
  paths <- DiatoViz:::shape_from_diatom(valid_diatom_code())
  expect_false(anyNA(paths))
  expect_true(all(file.exists(paths)))
})

test_that("clean_diatom_code() matches codes and scientific names", {
  withr_opt <- options(DiatoViz.verbose = FALSE)
  on.exit(options(withr_opt))

  expect_equal(
    clean_diatom_code(c("CPLA", "cpla", " Cpla ", "Cocconeis placentula", "Cocconeis_placentula")),
    rep("CPLA", 5)
  )
  expect_equal(clean_diatom_code(c("CPLA", "XXXX")), c("CPLA", "XXXX"))
  expect_equal(clean_diatom_code(c("CPLA", "XXXX"), keep_non_matches = FALSE), c("CPLA", NA))
  expect_equal(clean_diatom_code(NA_character_, keep_non_matches = FALSE), NA_character_)
  expect_error(clean_diatom_code(1))
})

test_that("clean_diatom_code() warns about non matches when verbose", {
  withr_opt <- options(DiatoViz.verbose = TRUE)
  on.exit(options(withr_opt))
  expect_warning(clean_diatom_code("XXXX"), "Not found")
})

test_that("shape_from_diatom() keeps the input length", {
  paths <- DiatoViz:::shape_from_diatom(c("CPLA", NA, "XXXX", "ALTG"))
  expect_length(paths, 4)
  expect_equal(is.na(paths), c(FALSE, TRUE, TRUE, FALSE))
})
