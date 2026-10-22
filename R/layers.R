#' List available OneBenthic spatial layers - OneBenthicAPI-9
#'
#' Wraps the `/list_rasters` route of OneBenthicAPI-9, returning the
#' catalogue of modelled spatial layers (e.g. assemblage classification,
#' species richness, trait expression, sensitivity, assemblage rarity)
#' available for download as GeoTIFF, as used by the
#' [OneBenthic Layers](https://rconnect.cefas.co.uk/onebenthic_layers/) app.
#'
#' **Confirmed** Pattern D endpoint (see `?onebenthicr`): API-9 is a
#' *named multi-route service*, not a single `API-9`-prefixed path.
#' `/list_rasters` takes no parameters and returns JSON.
#'
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return A [tibble::tibble] with one column, `layer`, listing available
#'   layer names - pass any of these to [ob_download_raster()].
#' @seealso [ob_download_raster()] to download a specific layer;
#'   [ob_download_raster_metadata()] for the legend/metadata CSV.
#' @examples
#' \dontrun{
#' ob_list_rasters()
#' }
#' @export
ob_list_rasters <- function(timeout = 120) {
  out <- ob_api_get(9, "list_rasters", format = "json", timeout = timeout, path_mode = "none")
  if (is.data.frame(out)) return(tibble::as_tibble(out))
  .ob_listing_to_tibble(out, "layer")
}

#' Download a OneBenthic spatial layer (GeoTIFF) - OneBenthicAPI-9
#'
#' Wraps the confirmed `/download_raster` route of OneBenthicAPI-9,
#' downloading a modelled spatial layer (e.g. biodiversity, sensitivity,
#' assemblage rarity, assemblage classification) as a GeoTIFF raster
#' (confirmed response media type `image/tiff`).
#'
#' @param layer Character. The name of the raster table to download, as
#'   returned by [ob_list_rasters()] (confirmed, required parameter
#'   `layer`), e.g. `"bolam_et_al_2023_response_traits_model"`.
#' @param destfile Optional path to save the downloaded `.tif` file to.
#'   Defaults to a temporary file.
#' @param as_raster Logical; if `TRUE` (default) and the `terra` package is
#'   installed, the downloaded file is read and returned as a
#'   `SpatRaster`. If `FALSE`, or `terra` is unavailable, the path to the
#'   downloaded file is returned instead.
#' @param timeout Request timeout in seconds (default 180; spatial layers
#'   can be large).
#'
#' @return A `SpatRaster` (if `terra` is available and `as_raster = TRUE`),
#'   otherwise a file path to the downloaded GeoTIFF.
#' @seealso [ob_list_rasters()] to see available layer names;
#'   [ob_download_raster_metadata()] for the legend/metadata CSV
#'   (descriptions, values, labels, hex colours) matching the layer's
#'   original publication symbology.
#' @examples
#' \dontrun{
#' r <- ob_download_raster("bolam_et_al_2023_response_traits_model")
#' }
#' @export
ob_download_raster <- function(layer, destfile = NULL, as_raster = TRUE, timeout = 180) {
  if (missing(layer)) {
    cli::cli_abort("{.arg layer} is required, e.g. {.code layer = \"bolam_et_al_2023_response_traits_model\"}. See {.fn ob_list_rasters}.")
  }
  path <- ob_api_get(9, "download_raster", layer = layer, format = "file",
                      destfile = destfile, timeout = timeout, path_mode = "none")
  if (isTRUE(as_raster) && requireNamespace("terra", quietly = TRUE)) {
    return(terra::rast(path))
  }
  path
}

#' Download layer legend/metadata (CSV) - OneBenthicAPI-9
#'
#' Wraps the confirmed `/download_raster_metadata` route of
#' OneBenthicAPI-9, downloading the legend/metadata for OneBenthic spatial
#' layers - descriptions, values, labels, and hex colour codes - as used
#' to reproduce the original publication map symbology in GIS software.
#'
#' **Confirmed** to return `text/csv`, so it is parsed here with
#' [utils::read.csv()] into a tibble, not [jsonlite::fromJSON()].
#'
#' @param timeout Request timeout in seconds (default 120).
#'
#' @return A [tibble::tibble] of layer legend/metadata (descriptions,
#'   values, labels, hex colours), covering all layers - the live docs
#'   show no parameters for this route.
#' @seealso [ob_list_rasters()], [ob_download_raster()].
#' @examples
#' \dontrun{
#' legend <- ob_download_raster_metadata()
#' }
#' @export
ob_download_raster_metadata <- function(timeout = 120) {
  ob_api_get(9, "download_raster_metadata", format = "csv", timeout = timeout, path_mode = "none")
}
