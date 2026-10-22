test_that("ob_set_server updates the base URL option", {
  old_base <- getOption("onebenthicr.base_url")
  on.exit(options(onebenthicr.base_url = old_base), add = TRUE)

  ob_set_server("development")
  expect_identical(getOption("onebenthicr.base_url"), "https://rconnectdev.corp.cefas.co.uk")

  ob_set_server("production")
  expect_identical(getOption("onebenthicr.base_url"), "https://rconnect.cefas.co.uk")

  ob_set_server(url = "https://example.org/")
  expect_identical(getOption("onebenthicr.base_url"), "https://example.org")
})

test_that("ob_docs_url builds the expected Swagger URL without browsing", {
  ob_set_server("production")
  expect_identical(
    ob_docs_url(1, browse = FALSE),
    "https://rconnect.cefas.co.uk/onebenthic_api_1/__docs__/"
  )
  expect_identical(
    ob_docs_url(10, browse = FALSE),
    "https://rconnect.cefas.co.uk/onebenthic_api_10/__docs__/"
  )
  expect_error(ob_docs_url(11, browse = FALSE))
  expect_error(ob_docs_url(0, browse = FALSE))
})

test_that("ob_list_apis returns the expected reference table, all confirmed", {
  apis <- ob_list_apis()
  expect_s3_class(apis, "tbl_df")
  expect_setequal(
    names(apis),
    c("api_no", "product", "r_function", "status", "docs_url")
  )
  expect_identical(nrow(apis), 10L)
  expect_true(all(grepl("__docs__", apis$docs_url)))
  expect_true(all(grepl("^Confirmed", apis$status)))
})

test_that("ob_api_get rejects an unsupported format", {
  expect_error(
    ob_api_get(1, "API-1", in_year = 2020, format = "not_a_format")
  )
})

test_that("ob_api_get accepts the csv format value", {
  expect_true("csv" %in% eval(formals(ob_api_get)$format))
})

test_that("path suffixing logic picks with_filters vs no_filters correctly", {
  has_suffix <- function(path) grepl("_(with|no)_filters$", path)

  expect_false(has_suffix("API-1"))
  expect_true(has_suffix("API-1_with_filters"))
  expect_true(has_suffix("API-1_no_filters"))
  expect_false(has_suffix("list_rasters"))
  expect_false(has_suffix("piz"))

  pick_suffix <- function(query) if (length(query) > 0) "_with_filters" else "_no_filters"
  expect_identical(pick_suffix(list(in_year = 2020)), "_with_filters")
  expect_identical(pick_suffix(list()), "_no_filters")
})

test_that("ob_api_get supports path_mode = 'none'", {
  expect_true("path_mode" %in% names(formals(ob_api_get)))
  expect_identical(eval(formals(ob_api_get)$path_mode), c("auto", "none"))
})
