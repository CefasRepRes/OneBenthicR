#' Data for the OneBenthic M-test Tool - OneBenthicAPI-6
#'
#' Wraps OneBenthicAPI-6, returning sediment data (percentage by Wentworth
#' class) from marine aggregate industry Regional Seabed Monitoring
#' Programme (RSMP) surveys, pre-formatted for use with the
#' [OneBenthic M-test Tool](https://rconnect.cefas.co.uk/onebenthic_mtest/),
#' which identifies ecologically significant changes in sediment
#' composition following the methodology of Cooper & Barry (2017).
#'
#' **Confirmed** Pattern B endpoint (see `?onebenthicr`): single bare
#' `API-6` path. Filters by survey name via `in_surveyname` (all
#' lowercase, no underscore) - **required**, and accepts a **single**
#' string only (`string`, not an array). Contrast with
#' [ob_faunalclusterid_data()] (API-5), which uses a differently-spelled
#' parameter that accepts multiple survey names at once.
#'
#' @param survey_name A single survey name string. **Required** - maps to
#'   the confirmed, required `in_surveyname` parameter. Call once per
#'   survey if you need several (see examples).
#' @param ... Additional query parameters forwarded to the API (see
#'   [ob_docs_url(6)][ob_docs_url()] for the current parameter set).
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return A [tibble::tibble] of RSMP sediment data (% Wentworth class).
#' @examples
#' \dontrun{
#' ob_mtest_data(
#'   survey_name = "South Coast Regional Seabed Monitoring Programme 2022"
#' )
#'
#' # Multiple surveys - API-6 only accepts one at a time, so loop and combine:
#' surveys <- c("South Coast Regional Seabed Monitoring Programme 2022",
#'              "<another survey name>")
#' do.call(rbind, lapply(surveys, function(s) ob_mtest_data(survey_name = s)))
#' }
#' @export
ob_mtest_data <- function(survey_name, ..., timeout = 120) {
  if (missing(survey_name)) {
    cli::cli_abort(c(
      "{.arg survey_name} is required.",
      "i" = "Maps to the confirmed, required {.code in_surveyname} parameter, e.g. {.code survey_name = \"South Coast Regional Seabed Monitoring Programme 2022\"}."
    ))
  }
  if (length(survey_name) > 1) {
    cli::cli_abort(c(
      "OneBenthicAPI-6 accepts a single survey name only (confirmed as a scalar {.cls string}, unlike API-5's array parameter).",
      "i" = "Call {.fn ob_mtest_data} once per survey name and combine the results, e.g. with {.fn rbind} or {.fn dplyr::bind_rows}."
    ))
  }
  ob_api_get(6, "API-6", in_surveyname = survey_name, ..., format = "json",
             timeout = timeout, path_mode = "none")
}
