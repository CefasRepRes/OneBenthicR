test_that(".ob_fetch_chunked splits years into the requested chunk size", {
  captured_years <- list()
  fake_fetch <- function(year, ..., timeout) {
    captured_years[[length(captured_years) + 1]] <<- year
    tibble::tibble(year_min = min(year), year_max = max(year), n = length(year))
  }

  out <- OneBenthicR:::.ob_fetch_chunked(
    fetch_fn = fake_fetch,
    years = 2000:2009,
    chunk_size = 3,
    label = "test",
    timeout = 30
  )

  expect_s3_class(out, "tbl_df")
  expect_identical(nrow(out), 4L)  # 10 years / chunk_size 3 -> 4 chunks (3,3,3,1)
  expect_identical(sum(out$n), 10L)
})

test_that(".ob_fetch_chunked skips failing chunks with a warning and keeps the rest", {
  fake_fetch <- function(year, ..., timeout) {
    if (identical(year, 2001L)) stop("simulated upstream failure")
    tibble::tibble(year = year)
  }

  expect_warning(
    out <- OneBenthicR:::.ob_fetch_chunked(
      fetch_fn = fake_fetch,
      years = 2000:2002,
      chunk_size = 1,
      label = "test",
      timeout = 30
    ),
    "failed and was skipped"
  )
  expect_identical(sort(out$year), c(2000L, 2002L))
})

test_that(".ob_fetch_chunked returns an empty tibble with a warning if everything fails", {
  fake_fetch <- function(year, ..., timeout) stop("always fails")

  expect_warning(
    out <- OneBenthicR:::.ob_fetch_chunked(
      fetch_fn = fake_fetch,
      years = 2000:2001,
      chunk_size = 1,
      label = "test",
      timeout = 30
    )
  )
  expect_identical(nrow(out), 0L)
})

test_that(".ob_listing_to_tibble unwraps a named-list JSON response to one row per item", {
  wrapped <- list(areas = c("106/1", "106/2", "127 (current: 2.6 km SIZ)"))
  out <- OneBenthicR:::.ob_listing_to_tibble(wrapped, "area_number")
  expect_s3_class(out, "tbl_df")
  expect_identical(names(out), "area_number")
  expect_identical(nrow(out), 3L)
  expect_identical(out$area_number[3], "127 (current: 2.6 km SIZ)")

  # bare array and data.frame inputs also give one row per item
  expect_identical(nrow(OneBenthicR:::.ob_listing_to_tibble(c("a", "b"), "x")), 2L)
  expect_identical(nrow(OneBenthicR:::.ob_listing_to_tibble(data.frame(v = c("a", "b", "c")), "x")), 3L)
})
