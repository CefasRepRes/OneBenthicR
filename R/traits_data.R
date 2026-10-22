#' Biological traits data - OneBenthicAPI-8
#'
#' Wraps OneBenthicAPI-8, returning benthic biological traits data held in
#' the OneBenthic database. Traits are sourced from Clare et al. (2022) and
#' cover both 'response' traits (e.g. life history, mobility) and 'effect'
#' traits (e.g. bioturbation mode, feeding guild).
#'
#' **Confirmed** Pattern C endpoint (see `?onebenthicr`): a single fixed
#' path, `API-8_no_filters`, with **zero query parameters** - the live
#' Swagger docs explicitly show "No parameters". There is no server-side
#' way to filter this endpoint; it always returns the full traits table.
#' Filter the result in R instead (see examples). The taxon name column
#' is `validname`.
#'
#' @param ... Optional arguments are accepted but ignored with a warning,
#'   because OneBenthicAPI-8 does not support server-side filters.
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return A [tibble::tibble] of taxon-level biological traits data (all
#'   taxa).
#' @examples
#' \dontrun{
#' traits <- ob_traits_data()
#' dplyr::filter(traits, validname == "Nephtys hombergii")
#' }
#' @export
ob_traits_data <- function(..., timeout = 120) {
  if (length(list(...))) {
    cli::cli_warn(c(
      "!" = "OneBenthicAPI-8 accepts no query parameters (confirmed) - the argument(s) you passed are ignored server-side.",
      "i" = "Filter the returned tibble in R instead, e.g. {.code dplyr::filter(traits, validname == \"Nephtys hombergii\")}."
    ))
  }
  ob_api_get(8, "API-8_no_filters", format = "json", timeout = timeout, path_mode = "none")
}
