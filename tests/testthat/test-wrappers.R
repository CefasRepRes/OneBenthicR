test_that("API-1 wrappers keep optional year/sieve_size (Pattern A, has unfiltered mode)", {
  expect_null(formals(ob_community_data)$year)
  expect_null(formals(ob_community_data)$sieve_size)
})

test_that("API-2 taxon data requires an AphiaID, via aphia_id or in_valid_aphiaid", {
  expect_true("aphia_id" %in% names(formals(ob_taxon_data)))
  expect_error(ob_taxon_data(), "required")
  expect_error(ob_taxon_data(aphia_id = 1, in_valid_aphiaid = 2), "not both")
  body_text <- deparse(body(ob_taxon_data))
  expect_true(any(grepl("in_valid_aphiaid\\s*=\\s*aphia_id", body_text)))
  expect_true(any(grepl('path_mode\\s*=\\s*"none"', body_text)))
})

test_that("API-3 sediment data requires year (confirmed: no unfiltered mode)", {
  expect_true("year" %in% names(formals(ob_sediment_data)))
  expect_error(ob_sediment_data(), "required")
})

test_that("API-4 MCZ data requires years, via year or in_year", {
  expect_true("year" %in% names(formals(ob_mcz_data)))
  expect_error(ob_mcz_data(), "required")
  expect_error(ob_mcz_data(year = 2014, in_year = 2015), "not both")
  body_text <- deparse(body(ob_mcz_data))
  expect_true(any(grepl("in_year\\s*=\\s*year", body_text)))
  expect_true(any(grepl('path_mode\\s*=\\s*"none"', body_text)))
})

test_that("API-5 faunal cluster ID data requires survey_name (array-capable)", {
  expect_true("survey_name" %in% names(formals(ob_faunalclusterid_data)))
  expect_error(ob_faunalclusterid_data(), "required")
})

test_that("API-6 M-test data requires a single survey_name (scalar only)", {
  expect_true("survey_name" %in% names(formals(ob_mtest_data)))
  expect_error(ob_mtest_data(), "required")
  expect_error(ob_mtest_data(survey_name = c("a", "b")), "single survey name")
})

test_that("API-7 non-native taxa keeps optional year mapped to in_year", {
  expect_null(formals(ob_nonnative_taxa)$taxon)
  expect_true("year" %in% names(formals(ob_nonnative_taxa)))
  body_text <- deparse(body(ob_nonnative_taxa))
  expect_true(any(grepl("in_year\\s*=\\s*year", body_text)))
  expect_true(any(grepl('path_mode\\s*=\\s*"none"', body_text)))
})

test_that("API-8 traits data takes no real parameters and warns if given any", {
  expect_true("..." %in% names(formals(ob_traits_data)))
  expect_false("taxon" %in% names(formals(ob_traits_data)))
  expect_warning(
    tryCatch(ob_traits_data(taxon = "x"), error = function(e) NULL),
    "no query parameters"
  )
})

test_that("API-9 functions exist under their release names", {
  expect_true(is.function(ob_list_rasters))
  expect_true(is.function(ob_download_raster))
  expect_true(is.function(ob_download_raster_metadata))
  expect_error(ob_download_raster(), "required")
})

test_that("API-10 functions exist with area_number required and correctly mapped", {
  expect_true(is.function(ob_aggregate_areas))
  expect_true(is.function(ob_piz))
  expect_true(is.function(ob_siz))
  expect_true(is.function(ob_piz_siz))

  expect_error(ob_piz(), "required")
  expect_error(ob_siz(), "required")
  expect_error(ob_piz_siz(), "required")

  expect_identical(OneBenthicR:::.ob_area_query(c("106/3", "107", "110/2")), "106/3,107,110/2")
  expect_identical(OneBenthicR:::.ob_area_query("106/3"), "106/3")
})

test_that("bulk wrappers exist with sensible defaults", {
  expect_true(is.function(ob_community_data_bulk))
  expect_true(is.function(ob_sediment_data_bulk))
  expect_identical(formals(ob_community_data_bulk)$chunk_size, 5)
  expect_identical(formals(ob_sediment_data_bulk)$chunk_size, 5)
})
