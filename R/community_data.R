#' Macrofaunal community data (grab/core) - OneBenthicAPI-1
#'
#' Wraps OneBenthicAPI-1, returning macrofaunal abundance and (where
#' available) biomass records for 0.1 m2 grab/core samples held in the
#' OneBenthic database.
#'
#' **Confirmed** Pattern A endpoint (see `?onebenthicr`): two real paths
#' exist, `API-1_with_filters` and `API-1_no_filters`, and [ob_api_get()]
#' switches between them automatically.
#'
#' @param year Optional integer vector of survey year(s) to retrieve, e.g.
#'   `2000` or `2000:2010`. Data are available from 1969 to the present.
#'   If omitted (together with `sieve_size`), the request is routed to the
#'   unfiltered `API-1_no_filters` endpoint. **Caution:** for a large year
#'   range this can trigger an upstream HTTP 504 Gateway Time-out that no
#'   `timeout` setting here can fix - use [ob_community_data_bulk()]
#'   instead for bulk/whole-dataset pulls.
#' @param sieve_size Optional numeric vector of sieve size(s) in mm to
#'   retrieve. Valid values are `1` and `0.5`. Leave `NULL` together with
#'   `year` for an unfiltered pull.
#' @param ... Additional query parameters forwarded to the API (see
#'   [ob_docs_url(1)][ob_docs_url()] for the current parameter set).
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return A [tibble::tibble] of macrofaunal abundance/biomass records, one
#'   row per taxon record per sample.
#' @seealso [ob_community_data_bulk()] for a chunked, gateway-timeout-safe
#'   way to retrieve a large year range.
#' @examples
#' \dontrun{
#' ob_community_data(year = 2000:2005, sieve_size = 1)
#' }
#' @export
ob_community_data <- function(year = NULL, sieve_size = NULL, ..., timeout = 120) {
  ob_api_get(1, "API-1", in_year = year, in_sieve_size_mm = sieve_size, ...,
             format = "json", timeout = timeout, path_mode = "auto")
}

#' Bulk macrofaunal community data, chunked by year - OneBenthicAPI-1
#'
#' A gateway-timeout-safe alternative to calling
#' `ob_community_data(year = NULL)` (unfiltered) for large pulls. Instead
#' of hitting `API-1_no_filters` - confirmed via direct Swagger testing to
#' return an HTTP 504 Gateway Time-out from the Azure Application Gateway
#' in front of Posit Connect for large pulls, a failure that occurs
#' upstream of this package's HTTP client and so cannot be fixed by
#' raising `timeout` - this function loops over `years` in chunks, calling
#' the working `API-1_with_filters` path once per chunk, and stitches the
#' results together.
#'
#' @param years Integer vector of years to retrieve. Defaults to `1969:`
#'   the current year (OneBenthic's full confirmed community-data range).
#' @param sieve_size Numeric vector of sieve size(s) in mm (default `1`;
#'   valid values are `1` and `0.5`), applied to every chunk.
#' @param chunk_size Integer; number of years requested per underlying API
#'   call (default `5`). Lower this if individual chunks are still slow
#'   or time out; raise it to make fewer, larger calls.
#' @param timeout Per-chunk request timeout in seconds (default 120).
#' @param ... Additional query parameters forwarded to every chunk's
#'   request.
#'
#' @return A [tibble::tibble] with all chunks row-bound together. Chunks
#'   that fail after retries are skipped with a warning rather than
#'   aborting the whole pull, so you still get partial results.
#' @examples
#' \dontrun{
#' comm_all <- ob_community_data_bulk()
#' comm_recent <- ob_community_data_bulk(years = 2015:2025, chunk_size = 3)
#' }
#' @export
ob_community_data_bulk <- function(years = 1969:as.integer(format(Sys.Date(), "%Y")),
                                    sieve_size = 1,
                                    chunk_size = 5,
                                    timeout = 120,
                                    ...) {
  .ob_fetch_chunked(
    fetch_fn = function(year, ..., timeout) {
      ob_community_data(year = year, sieve_size = sieve_size, ..., timeout = timeout)
    },
    years = years,
    chunk_size = chunk_size,
    label = "Fetching OneBenthic community data",
    ...,
    timeout = timeout
  )
}
