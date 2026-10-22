#' Sediment particle size data (grab/core) - OneBenthicAPI-3
#'
#' Wraps OneBenthicAPI-3, returning sediment particle size analysis (PSA)
#' data (percentage by Wentworth/phi class) for grab/core samples held in
#' the OneBenthic database.
#'
#' **Confirmed** Pattern B endpoint (see `?onebenthicr`): single bare
#' `API-3` path, no with_filters/no_filters split. The `in_year` parameter
#' is **required** - there is no unfiltered mode for this endpoint at all.
#'
#' @param year Integer vector of survey year(s) to retrieve, e.g. `2000`
#'   or `2000:2010`. **Required** (maps to the confirmed, required
#'   `in_year` query parameter, `array[integer]`). For a large range, use
#'   [ob_sediment_data_bulk()] to chunk the request and avoid the class of
#'   upstream gateway timeout confirmed on API-1's unfiltered pull.
#' @param ... Additional query parameters forwarded to the API (see
#'   [ob_docs_url(3)][ob_docs_url()] for the current parameter set).
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return A [tibble::tibble] of raw sediment PSA (% phi) records, one row
#'   per sieve fraction per sample. Use `dplyr::group_by()`/`summarise()`
#'   to collapse into summary mud/sand/gravel fractions, e.g.:
#'   ```r
#'   sed <- ob_sediment_data(year = 2000:2020)
#'   dplyr::summarise(
#'     dplyr::group_by(sed, sample_code),
#'     mud    = sum(percentage[sieve_mm < 0.063], na.rm = TRUE),
#'     sand   = sum(percentage[sieve_mm >= 0.063 & sieve_mm < 2], na.rm = TRUE),
#'     gravel = sum(percentage[sieve_mm >= 2], na.rm = TRUE)
#'   )
#'   ```
#' @seealso [ob_sediment_data_bulk()] for a chunked, gateway-timeout-safe
#'   way to retrieve a large year range; [ob_mtest_data()] for RSMP
#'   sediment data pre-formatted for the M-test Tool.
#' @examples
#' \dontrun{
#' ob_sediment_data(year = 2000:2005)
#' }
#' @export
ob_sediment_data <- function(year, ..., timeout = 120) {
  if (missing(year)) {
    cli::cli_abort(c(
      "{.arg year} is required.",
      "i" = "OneBenthicAPI-3 has no unfiltered/no_filters mode (confirmed) - {.code in_year} is a mandatory parameter."
    ))
  }
  ob_api_get(3, "API-3", in_year = year, ..., format = "json", timeout = timeout,
             path_mode = "none")
}

#' Bulk sediment particle size data, chunked by year - OneBenthicAPI-3
#'
#' A gateway-timeout-safe way to retrieve a large year range from API-3,
#' whose `in_year` parameter is required (there is no unfiltered pull to
#' avoid in the first place, but very large `in_year` arrays risk the same
#' class of upstream Azure Application Gateway timeout confirmed on API-1
#' - see [ob_community_data_bulk()] for details). Loops over `years` in
#' chunks and stitches the results together.
#'
#' @param years Integer vector of years to retrieve. Defaults to `1969:`
#'   the current year.
#' @param chunk_size Integer; number of years requested per underlying API
#'   call (default `5`).
#' @param timeout Per-chunk request timeout in seconds (default 120).
#' @param ... Additional query parameters forwarded to every chunk's
#'   request.
#'
#' @return A [tibble::tibble] with all chunks row-bound together.
#' @seealso [ob_sediment_data()] for a single, already-scoped request.
#' @examples
#' \dontrun{
#' sed_all <- ob_sediment_data_bulk()
#' }
#' @export
ob_sediment_data_bulk <- function(years = 1969:as.integer(format(Sys.Date(), "%Y")),
                                   chunk_size = 5,
                                   timeout = 120,
                                   ...) {
  .ob_fetch_chunked(
    fetch_fn = function(year, ..., timeout) {
      ob_sediment_data(year = year, ..., timeout = timeout)
    },
    years = years,
    chunk_size = chunk_size,
    label = "Fetching OneBenthic sediment data",
    ...,
    timeout = timeout
  )
}
