#' MCZ macrofaunal data (grab/core) - OneBenthicAPI-4
#'
#' Wraps OneBenthicAPI-4, returning macrofaunal abundance and (where
#' available) biomass data from grab/core samples located within UK Marine
#' Conservation Zones (MCZ).
#'
#' **Confirmed** Pattern B endpoint (see `?onebenthicr`): single bare
#' `API-4` path. The only parameter is `in_year` (`array[integer]`) and it
#' is **required**. There is no MCZ-name filter on this endpoint - subset
#' by MCZ client-side after retrieving the years you need.
#'
#' You can supply the years either with the friendly `year` argument or
#' with the API's own parameter name, `in_year` (passed through `...`) -
#' `ob_mcz_data(year = 2014:2019)` and `ob_mcz_data(in_year = 2014:2019)`
#' are equivalent.
#'
#' @param year Integer vector of survey year(s) to retrieve, e.g.
#'   `2014:2019`. **Required**. Sent as `in_year`.
#' @param ... Additional query parameters forwarded to the API as-is,
#'   including `in_year` itself (see [ob_docs_url(4)][ob_docs_url()]).
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return A [tibble::tibble] of macrofaunal abundance/biomass records from
#'   MCZ samples.
#' @examples
#' \dontrun{
#' ob_mcz_data(in_year = 2014:2019)
#' ob_mcz_data(year = 2014:2019)
#' }
#' @export
ob_mcz_data <- function(year = NULL, ..., timeout = 120) {
  extra <- list(...)
  has_api_name <- !is.null(extra[["in_year"]])
  if (is.null(year) && !has_api_name) {
    cli::cli_abort(c(
      "{.arg year} is required.",
      "i" = "OneBenthicAPI-4 filters on {.code in_year} (mandatory), e.g. {.code ob_mcz_data(in_year = 2014:2019)} or {.code ob_mcz_data(year = 2014:2019)}."
    ))
  }
  if (!is.null(year) && has_api_name) {
    cli::cli_abort("Supply either {.arg year} or {.arg in_year}, not both.")
  }
  ob_api_get(4, "API-4", in_year = year, ..., format = "json", timeout = timeout,
             path_mode = "none")
}
