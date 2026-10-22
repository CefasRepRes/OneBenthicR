#' List available marine aggregate extraction areas - OneBenthicAPI-10
#'
#' Wraps the confirmed `/areas` route of OneBenthicAPI-10, listing the
#' marine aggregate licence area numbers available for PIZ/SIZ polygon
#' lookup via [ob_piz()] / [ob_siz()].
#'
#' **Confirmed** Pattern D endpoint (see `?onebenthicr`): API-10 is a named
#' multi-route service, not a single `API-10`-prefixed path. `/areas`
#' takes no parameters and returns JSON.
#'
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return A [tibble::tibble] with one column, `area_number`, and one row
#'   per available licence area (`106/3`-style notation; some entries are
#'   suffixed, e.g. `127 (current: 2.6 km SIZ)` - these are valid for both
#'   [ob_piz()] and [ob_siz()], so pass values exactly as returned).
#' @examples
#' \dontrun{
#' ob_aggregate_areas()
#' }
#' @export
ob_aggregate_areas <- function(timeout = 120) {
  out <- ob_api_get(10, "areas", format = "json", timeout = timeout, path_mode = "none")
  # The API returns {"areas": ["106/1", "106/2", ...]} - unwrap to one row per area.
  .ob_listing_to_tibble(out, "area_number")
}

.ob_area_query <- function(area_number) paste(area_number, collapse = ",")

#' Primary Impact Zone (PIZ) polygon(s) - OneBenthicAPI-10
#'
#' Wraps the confirmed `/piz` route of OneBenthicAPI-10, returning the
#' Primary Impact Zone (PIZ) polygon(s) for one or more marine aggregate
#' extraction licence areas.
#'
#' **Confirmed:** parameter is a **query** parameter (not a URL path
#' segment, despite how the endpoint's own prose description reads) named
#' `area_numbe` - note this spelling, missing the final "r", is confirmed
#' from the live Swagger docs and is used verbatim on the wire; this
#' function's argument is spelled correctly as `area_number` and mapped
#' internally, so you don't need to remember the typo yourself. Multiple
#' areas are comma-separated, e.g. `"106/3,107,110/2"` - a vector supplied
#' to `area_number` is joined automatically. Confirmed response type is
#' GeoJSON.
#'
#' @param area_number Character vector of one or more licence area
#'   numbers (confirmed `106/3`-style notation), **required**. See
#'   [ob_aggregate_areas()] for valid values.
#' @param as_sf Logical; if `TRUE` (default) and the `sf` package is
#'   installed, an `sf` object is returned. If `FALSE`, or `sf` is
#'   unavailable, the parsed JSON/GeoJSON list is returned instead.
#' @param ... Additional query parameters forwarded to the API.
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return An `sf` object (if `sf` is available and `as_sf = TRUE`) with
#'   PIZ polygon(s), otherwise a parsed list.
#' @seealso [ob_siz()] for the associated Secondary Impact Zone;
#'   [ob_piz_siz()] for both at once.
#' @examples
#' \dontrun{
#' ob_piz(area_number = "106/3")
#' ob_piz(area_number = c("106/3", "107"))
#' }
#' @export
ob_piz <- function(area_number, as_sf = TRUE, ..., timeout = 120) {
  if (missing(area_number)) {
    cli::cli_abort("{.arg area_number} is required, e.g. {.code area_number = \"106/3\"}. See {.fn ob_aggregate_areas} for valid values.")
  }
  format <- if (isTRUE(as_sf) && requireNamespace("sf", quietly = TRUE)) "sf" else "json"
  ob_api_get(10, "piz", area_numbe = .ob_area_query(area_number), ...,
             format = format, timeout = timeout, path_mode = "none")
}

#' Secondary Impact Zone (SIZ) polygon(s) - OneBenthicAPI-10
#'
#' Wraps the confirmed `/siz` route of OneBenthicAPI-10, returning the
#' Secondary Impact Zone (SIZ) polygon(s) for one or more marine aggregate
#' extraction licence areas. See [ob_piz()] for full details of the
#' confirmed parameter (`area_numbe`, note the spelling) and response
#' format (GeoJSON) - identical here.
#'
#' @inheritParams ob_piz
#' @return An `sf` object (if `sf` is available and `as_sf = TRUE`) with
#'   SIZ polygon(s), otherwise a parsed list.
#' @seealso [ob_piz()] for the associated Primary Impact Zone;
#'   [ob_piz_siz()] for both at once.
#' @examples
#' \dontrun{
#' ob_siz(area_number = "106/3")
#' }
#' @export
ob_siz <- function(area_number, as_sf = TRUE, ..., timeout = 120) {
  if (missing(area_number)) {
    cli::cli_abort("{.arg area_number} is required, e.g. {.code area_number = \"106/3\"}. See {.fn ob_aggregate_areas} for valid values.")
  }
  format <- if (isTRUE(as_sf) && requireNamespace("sf", quietly = TRUE)) "sf" else "json"
  ob_api_get(10, "siz", area_numbe = .ob_area_query(area_number), ...,
             format = format, timeout = timeout, path_mode = "none")
}

#' PIZ and SIZ polygons together - OneBenthicAPI-10
#'
#' Convenience wrapper calling both [ob_piz()] and [ob_siz()] for the same
#' licence area(s) and returning both results together. There is no
#' single-call "PIZ+SIZ combined" or "all areas" route on the live API -
#' `area_number` is required for both underlying calls.
#'
#' @inheritParams ob_piz
#' @return A named list with two elements, `piz` and `siz`, each as
#'   returned by [ob_piz()] / [ob_siz()] respectively.
#' @examples
#' \dontrun{
#' zones <- ob_piz_siz(area_number = "106/3")
#' zones$piz
#' zones$siz
#' }
#' @export
ob_piz_siz <- function(area_number, as_sf = TRUE, ..., timeout = 120) {
  if (missing(area_number)) {
    cli::cli_abort("{.arg area_number} is required (there is no 'all areas' pull for polygons). See {.fn ob_aggregate_areas} for valid values.")
  }
  list(
    piz = ob_piz(area_number = area_number, as_sf = as_sf, ..., timeout = timeout),
    siz = ob_siz(area_number = area_number, as_sf = as_sf, ..., timeout = timeout)
  )
}
