#' Data for the OneBenthic Faunal Cluster ID Tool - OneBenthicAPI-5
#'
#' Wraps OneBenthicAPI-5, returning family-level macrofaunal abundance data
#' pre-formatted for use with the
#' [OneBenthic Faunal Cluster ID Tool](https://rconnect.cefas.co.uk/onebenthic_faunalclusterid/),
#' which matches new faunal data to existing assemblage cluster groups
#' identified using machine learning (Cooper & Barry, 2020).
#'
#' **Confirmed** Pattern B endpoint (see `?onebenthicr`): single bare
#' `API-5` path. Filters by survey name via `in_Survey_name` (note the
#' capital S) - **required**, and accepts multiple survey names
#' (`array[string]`). Contrast with [ob_mtest_data()] (API-6), which uses
#' a differently-spelled, single-value-only survey name parameter.
#'
#' @param survey_name Character vector of one or more survey name(s) to
#'   retrieve. **Required** - maps to the confirmed, required
#'   `in_Survey_name` parameter.
#' @param ... Additional query parameters forwarded to the API (see
#'   [ob_docs_url(5)][ob_docs_url()] for the current parameter set).
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return A [tibble::tibble] of family-level macrofaunal abundance data.
#' @examples
#' \dontrun{
#' ob_faunalclusterid_data(survey_name = "POSEIDON Lot 1 North Sea")
#' ob_faunalclusterid_data(
#'   survey_name = c("POSEIDON Lot 1 North Sea", "Farnes East MCZ 2014")
#' )
#' }
#' @export
ob_faunalclusterid_data <- function(survey_name, ..., timeout = 120) {
  if (missing(survey_name)) {
    cli::cli_abort(c(
      "{.arg survey_name} is required.",
      "i" = "Maps to the confirmed, required {.code in_Survey_name} parameter, e.g. {.code survey_name = \"POSEIDON Lot 1 North Sea\"}."
    ))
  }
  ob_api_get(5, "API-5", in_Survey_name = survey_name, ..., format = "json",
             timeout = timeout, path_mode = "none")
}
