#' onebenthicr: Programmatic access to the Cefas OneBenthic database
#'
#' The **onebenthicr** package wraps the OneBenthicAPI endpoints published on
#' the OneBenthic Portal (<https://rconnect.cefas.co.uk/onebenthic_portal/>),
#' providing idiomatic R functions for retrieving benthic macrofaunal,
#' sediment, traits, non-native species and spatial-model data held in the
#' OneBenthic database (Cooper & Bolam), without needing to hand-build
#' `GET` requests.
#'
#' @section Getting started:
#' Every wrapper function ultimately calls [ob_api_get()], which builds and
#' issues the HTTP request, handles repeated/array query parameters,
#' retries transient failures, and parses the response (JSON, CSV, GeoJSON
#' or GeoTIFF) into a standard R object (a [tibble::tibble], an `sf`
#' object, or a `SpatRaster`/file path).
#'
#' Use [ob_list_apis()] to see every documented endpoint, its purpose, its
#' confirmed status, and its live Swagger documentation URL, and
#' [ob_set_server()] to point the package at the internal development
#' server if you have access.
#'
#' @section Endpoint URL patterns:
#' Individually checking each endpoint's live Swagger documentation
#' revealed **four distinct URL conventions** in use across the
#' OneBenthicAPI suite - a single generic strategy cannot handle all of
#' them, which is why each wrapper hard-codes the pattern confirmed for
#' its own endpoint:
#'
#' \describe{
#'   \item{Pattern A - with_filters/no_filters pair}{Two real paths exist,
#'     e.g. `API-1_with_filters` and `API-1_no_filters`; [ob_api_get()]
#'     picks the right one automatically based on whether filter
#'     parameters are supplied (`path_mode = "auto"`, the default).
#'     Confirmed for **API-1 only**.}
#'   \item{Pattern B - single bare path, accepts query parameters}{One
#'     fixed path, e.g. `API-7`, with parameters entered directly in the
#'     Swagger "Try it out" form. Use `path_mode = "none"` to call it
#'     directly. Confirmed for **API-2, API-3, API-4, API-5, API-6,
#'     API-7**.}
#'   \item{Pattern C - single fixed path, no parameters at all}{One fixed
#'     path that always returns the whole dataset with no filtering
#'     mechanism whatsoever. Confirmed for **API-8**
#'     (`API-8_no_filters`).}
#'   \item{Pattern D - named multi-route service}{Several distinct,
#'     human-named routes under the same API number (not prefixed
#'     `API-n`), each with their own parameters. Confirmed for **API-9**
#'     (`/list_rasters`, `/download_raster`, `/download_raster_metadata`)
#'     and **API-10** (`/areas`, `/piz`, `/siz`).}
#' }
#'
#' @section Endpoint reference:
#' All ten endpoints have now been confirmed against the live Swagger
#' documentation and/or working calls:
#'
#' \describe{
#'   \item{API-1 (community data)}{Pattern A. Parameters `in_year`
#'     (array\\[integer\\]), `in_sieve_size_mm`. The `API-1_no_filters` path
#'     is confirmed to trigger an upstream Azure Application Gateway HTTP
#'     504 for large pulls - use [ob_community_data_bulk()] instead.}
#'   \item{API-2 (taxon data)}{Pattern B. Parameter `in_valid_aphiaid`
#'     (array\\[integer\\], **required**) - a numeric WoRMS AphiaID, not a
#'     taxon name.}
#'   \item{API-3 (sediment data)}{Pattern B. Parameter `in_year`
#'     (array\\[integer\\]), **required** - no unfiltered mode exists. Use
#'     [ob_sediment_data_bulk()] for large year ranges.}
#'   \item{API-4 (MCZ macrofaunal data)}{Pattern B. Parameter `in_year`
#'     (array\\[integer\\]), **required**. There is no MCZ-name filter.}
#'   \item{API-5 (Faunal Cluster ID Tool data)}{Pattern B. Parameter
#'     `in_Survey_name` (array\\[string\\], note the capital S),
#'     **required**.}
#'   \item{API-6 (M-test Tool data)}{Pattern B. Parameter `in_surveyname`
#'     (single string, all lowercase - a different spelling/shape from
#'     API-5's equivalent), **required**.}
#'   \item{API-7 (non-native taxa)}{Pattern B. Parameter `in_year`,
#'     optional in practice.}
#'   \item{API-8 (traits data)}{Pattern C (`API-8_no_filters`). Zero
#'     parameters - filter the returned tibble in R instead.}
#'   \item{API-9 (OneBenthic Layers)}{Pattern D: `/list_rasters` (no
#'     params, JSON), `/download_raster` (param `layer`, required, returns
#'     `image/tiff`), and `/download_raster_metadata` (no params, returns
#'     `text/csv`).}
#'   \item{API-10 (Marine Aggregate PIZ/SIZ)}{Pattern D: `/areas` (no
#'     params, JSON), `/piz` and `/siz` (param `area_numbe` - note the
#'     confirmed non-standard spelling, missing the final "r" -
#'     comma-separated for multiple areas, required, both return
#'     GeoJSON).}
#' }
#'
#' @section Available endpoints:
#' \describe{
#'   \item{[ob_community_data()], [ob_community_data_bulk()]}{OneBenthicAPI-1}
#'   \item{[ob_taxon_data()]}{OneBenthicAPI-2}
#'   \item{[ob_sediment_data()], [ob_sediment_data_bulk()]}{OneBenthicAPI-3}
#'   \item{[ob_mcz_data()]}{OneBenthicAPI-4}
#'   \item{[ob_faunalclusterid_data()]}{OneBenthicAPI-5}
#'   \item{[ob_mtest_data()]}{OneBenthicAPI-6}
#'   \item{[ob_nonnative_taxa()]}{OneBenthicAPI-7}
#'   \item{[ob_traits_data()]}{OneBenthicAPI-8}
#'   \item{[ob_list_rasters()], [ob_download_raster()], [ob_download_raster_metadata()]}{OneBenthicAPI-9}
#'   \item{[ob_aggregate_areas()], [ob_piz()], [ob_siz()], [ob_piz_siz()]}{OneBenthicAPI-10}
#' }
#'
#' @keywords internal
"_PACKAGE"
