#' Taxon occurrence data (grab/core) - OneBenthicAPI-2
#'
#' Wraps OneBenthicAPI-2, returning occurrence records (with location and
#' abundance) for taxa across the OneBenthic grab/core database, filtered
#' by **AphiaID** (the numeric WoRMS taxon identifier, see
#' <https://www.marinespecies.org>) rather than by taxon name.
#'
#' **Confirmed** Pattern B endpoint (see `?onebenthicr`): single bare
#' `API-2` path. The filter parameter is `in_valid_aphiaid`
#' (`array[integer]`) and it is **required**.
#'
#' You can supply the AphiaID(s) either with the friendly `aphia_id`
#' argument or with the API's own parameter name, `in_valid_aphiaid`
#' (passed through `...`) - the two are equivalent, so
#' `ob_taxon_data(aphia_id = 130867)` and
#' `ob_taxon_data(in_valid_aphiaid = 130867)` give the same result.
#'
#' @param aphia_id Numeric vector of one or more valid AphiaID codes
#'   (e.g. `130867` for *Sabellaria spinulosa*; look codes up at
#'   <https://www.marinespecies.org>). Sent as `in_valid_aphiaid`.
#' @param ... Additional query parameters forwarded to the API as-is,
#'   including `in_valid_aphiaid` itself (see
#'   [ob_docs_url(2)][ob_docs_url()]).
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return A [tibble::tibble] of taxon occurrence records.
#' @examples
#' \dontrun{
#' # 130867 = Sabellaria spinulosa (WoRMS AphiaID)
#' ob_taxon_data(in_valid_aphiaid = 130867)
#' ob_taxon_data(aphia_id = 130867)
#' }
#' @export
ob_taxon_data <- function(aphia_id = NULL, ..., timeout = 120) {
  extra <- list(...)
  has_api_name <- !is.null(extra[["in_valid_aphiaid"]])
  if (is.null(aphia_id) && !has_api_name) {
    cli::cli_abort(c(
      "An AphiaID is required.",
      "i" = "OneBenthicAPI-2 filters on {.code in_valid_aphiaid} (mandatory), e.g. {.code ob_taxon_data(in_valid_aphiaid = 130867)} or {.code ob_taxon_data(aphia_id = 130867)}."
    ))
  }
  if (!is.null(aphia_id) && has_api_name) {
    cli::cli_abort("Supply either {.arg aphia_id} or {.arg in_valid_aphiaid}, not both.")
  }
  ob_api_get(2, "API-2", in_valid_aphiaid = aphia_id, ..., format = "json",
             timeout = timeout, path_mode = "none")
}
