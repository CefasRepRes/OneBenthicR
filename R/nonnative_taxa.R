#' UK priority non-native taxa - OneBenthicAPI-7
#'
#' Wraps OneBenthicAPI-7, returning UK priority non-native benthic taxa
#' held in the OneBenthic database, including distribution and temporal
#' spread information used by the
#' [OneBenthic Non-Native Species Tool](https://rconnect.cefas.co.uk/onebenthic_nonnativespecies/).
#'
#' **Confirmed** Pattern B endpoint (see `?onebenthicr`): single bare
#' `API-7` path (no with_filters/no_filters split). The confirmed,
#' working filter parameter is `in_year`, and it is optional.
#'
#' @param taxon Optional character vector of one or more non-native taxon
#'   names to filter to.
#' @param year Optional integer/character vector of survey year(s) to
#'   filter to, e.g. `2001` or `2001:2005`. Mapped to the confirmed
#'   `in_year` parameter. If omitted (together with `taxon`), all
#'   priority non-native taxa records are returned.
#' @param ... Additional query parameters forwarded to the API as-is (see
#'   [ob_docs_url(7)][ob_docs_url()] for the current parameter set).
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return A [tibble::tibble] of UK priority non-native taxa records.
#' @examples
#' \dontrun{
#' ob_nonnative_taxa()
#' ob_nonnative_taxa(year = 2001)
#' }
#' @export
ob_nonnative_taxa <- function(taxon = NULL, year = NULL, ..., timeout = 120) {
  ob_api_get(7, "API-7", in_taxon = taxon, in_year = year, ...,
             format = "json", timeout = timeout, path_mode = "none")
}
