#' Point onebenthicr at a different OneBenthic server
#'
#' By default all requests are sent to the public production server
#' (`https://rconnect.cefas.co.uk`). Cefas staff with access to the internal
#' development server can switch to it (e.g. to test unreleased endpoints),
#' or supply any other base URL directly.
#'
#' @param server One of `"production"` (default) or `"development"`.
#'   Ignored if `url` is supplied.
#' @param url Optional. A custom base URL (no trailing slash) to use instead
#'   of the built-in production/development servers.
#'
#' @return The base URL now in effect, invisibly.
#' @examples
#' \dontrun{
#' ob_set_server("development")
#' ob_set_server(url = "https://rconnectdev.corp.cefas.co.uk")
#' ob_set_server("production")
#' }
#' @export
ob_set_server <- function(server = c("production", "development"), url = NULL) {
  if (!is.null(url)) {
    base <- sub("/+$", "", url)
  } else {
    server <- match.arg(server)
    base <- switch(server,
      production  = "https://rconnect.cefas.co.uk",
      development = "https://rconnectdev.corp.cefas.co.uk"
    )
  }
  options(OneBenthicR.base_url = base)
  cli::cli_alert_success("OneBenthic base URL set to {.url {base}}")
  invisible(base)
}

.ob_base_url <- function() {
  getOption("OneBenthicR.base_url", "https://rconnect.cefas.co.uk")
}

#' Reference table of documented OneBenthicAPI endpoints
#'
#' Returns the catalogue of OneBenthicAPI endpoints as published on the
#' OneBenthic Portal API tab, together with the wrapper function(s) in
#' this package that call each one, its confirmed URL pattern (see
#' `?onebenthicr`), and a link to its live Swagger documentation.
#'
#' @return A [tibble::tibble] with columns `api_no`, `product`,
#'   `r_function`, `status` and `docs_url`.
#' @examples
#' ob_list_apis()
#' @export
ob_list_apis <- function() {
  df <- data.frame(
    api_no = 1:10,
    product = c(
      "Community data (grab/core)",
      "Taxon data (grab/core)",
      "Sediment data (grab/core)",
      "MCZ Macrofaunal data (grab/core)",
      "Data for the Faunal Cluster ID Tool",
      "Data for the M-test Tool",
      "UK Priority Non-Native taxa",
      "Traits",
      "OneBenthic Layers",
      "Marine Aggregate PIZ/SIZ"
    ),
    r_function = c(
      "ob_community_data() / ob_community_data_bulk()",
      "ob_taxon_data()",
      "ob_sediment_data() / ob_sediment_data_bulk()",
      "ob_mcz_data()",
      "ob_faunalclusterid_data()",
      "ob_mtest_data()",
      "ob_nonnative_taxa()",
      "ob_traits_data()",
      "ob_list_rasters() / ob_download_raster() / ob_download_raster_metadata()",
      "ob_aggregate_areas() / ob_piz() / ob_siz() / ob_piz_siz()"
    ),
    status = c(
      "Confirmed: with_filters/no_filters pair; in_year, in_sieve_size_mm",
      "Confirmed: single bare path; in_valid_aphiaid (required, array of AphiaIDs)",
      "Confirmed: single bare path; in_year (required, array)",
      "Confirmed: single bare path; in_year (required, array)",
      "Confirmed: single bare path; in_Survey_name (required, array)",
      "Confirmed: single bare path; in_surveyname (required, scalar)",
      "Confirmed: single bare path; in_year (optional)",
      "Confirmed: fixed path API-8_no_filters; zero parameters",
      "Confirmed: named routes /list_rasters, /download_raster, /download_raster_metadata",
      "Confirmed: named routes /areas, /piz, /siz; param area_numbe"
    ),
    stringsAsFactors = FALSE
  )
  df$docs_url <- sprintf("%s/onebenthic_api_%d/__docs__/", .ob_base_url(), df$api_no)
  tibble::as_tibble(df)
}

#' Get the live Swagger documentation URL for a OneBenthicAPI endpoint
#'
#' @param api_no Integer API number (1-10, matching the OneBenthic Portal
#'   API tab numbering).
#' @param browse Logical; if `TRUE` (default is interactive session only)
#'   open the URL in the default browser.
#' @return A URL string, invisibly if browsed.
#' @examples
#' \dontrun{
#' ob_docs_url(1)
#' }
#' @export
ob_docs_url <- function(api_no, browse = interactive()) {
  stopifnot(is.numeric(api_no), length(api_no) == 1, api_no >= 1, api_no <= 10)
  url <- sprintf("%s/onebenthic_api_%d/__docs__/", .ob_base_url(), as.integer(api_no))
  if (isTRUE(browse)) utils::browseURL(url)
  url
}

#' Low-level OneBenthicAPI request
#'
#' The engine used by every `ob_*_data()` / `ob_*()` wrapper in this
#' package. Provided directly for endpoints or response types not yet
#' covered by a dedicated wrapper, or to inspect the raw response. See
#' `?onebenthicr` for the full breakdown of the four confirmed URL
#' patterns used across OneBenthicAPI endpoints (`path_mode` below
#' selects between them).
#'
#' @param api_no Integer OneBenthicAPI number, e.g. `1` for
#'   `onebenthic_api_1`.
#' @param path The endpoint path appended after the API number segment.
#'   For Pattern A endpoints (currently only API-1), pass the path
#'   *without* a `_with_filters`/`_no_filters` suffix and leave
#'   `path_mode = "auto"` (default) - the correct suffix is chosen
#'   automatically based on whether `...` supplies any parameters. For
#'   every other confirmed endpoint (Patterns B, C and D), pass the exact,
#'   full path (e.g. `"API-7"`, `"API-8_no_filters"`, `"list_rasters"`,
#'   `"piz"`) and set `path_mode = "none"` to call it directly with no
#'   suffix guessing.
#' @param ... Named query parameters passed to the API, e.g.
#'   `in_year = 2000:2005`. Vector values are exploded into repeated query
#'   parameters (`in_year=2000&in_year=2001&...`), matching how the
#'   OneBenthicAPI Swagger UI constructs multi-value filters.
#' @param format One of `"json"` (default; parsed with [jsonlite::fromJSON()]
#'   into a tibble), `"csv"` (parsed with [utils::read.csv()] into a
#'   tibble - use for endpoints confirmed to return `text/csv`, e.g.
#'   `/download_raster_metadata`), `"sf"` (parsed as GeoJSON/spatial data
#'   via the `sf` package), `"raw"` (the raw [httr2::response] object), or
#'   `"file"` (response body saved to a temporary file, path returned -
#'   useful for binary formats such as GeoTIFF).
#' @param timeout Request timeout in seconds. Defaults to
#'   `getOption("onebenthicr.timeout", 120)`. Only controls how long this R
#'   session waits; cannot override an upstream gateway timeout (see
#'   `?onebenthicr`, API-1).
#' @param destfile Only used when `format = "file"`. Path to save the
#'   response body to; defaults to a temporary file with an inferred
#'   extension.
#' @param path_mode One of `"auto"` (Pattern A: guess with_filters/
#'   no_filters and fall back to the bare path on error) or `"none"`
#'   (Patterns B/C/D: always call `path` exactly as given, with no
#'   suffixing). Default `"auto"` as the low-level default; every exported wrapper passes the value
#'   confirmed correct for its endpoint explicitly.
#'
#' @return Depends on `format`; see above.
#' @examples
#' \dontrun{
#' ob_api_get(1, "API-1", in_year = 2000, in_sieve_size_mm = 1)
#' ob_api_get(7, "API-7", in_year = 2001, path_mode = "none")
#' ob_api_get(9, "list_rasters", path_mode = "none")
#' }
#' @export
ob_api_get <- function(api_no,
                        path,
                        ...,
                        format = c("json", "csv", "sf", "raw", "file"),
                        timeout = getOption("onebenthicr.timeout", 120),
                        destfile = NULL,
                        path_mode = c("auto", "none")) {
  format <- match.arg(format)
  path_mode <- match.arg(path_mode)
  query <- list(...)
  query <- query[!vapply(query, is.null, logical(1))]

  endpoint <- sprintf("onebenthic_api_%d", as.integer(api_no))
  has_suffix <- grepl("_(with|no)_filters$", path)

  if (path_mode == "none" || has_suffix) {
    resp <- .ob_perform(endpoint, path, query, timeout)
  } else {
    suffix <- if (length(query) > 0) "_with_filters" else "_no_filters"
    tried_path <- paste0(path, suffix)
    resp <- .ob_perform(endpoint, tried_path, query, timeout)
    if (httr2::resp_status(resp) >= 400) {
      # Confirmed for API-1 only - other endpoints don't use this suffix
      # convention at all, so fall back to the bare path and use
      # whichever response actually succeeded.
      fallback_resp <- .ob_perform(endpoint, path, query, timeout)
      if (httr2::resp_status(fallback_resp) < httr2::resp_status(resp)) {
        cli::cli_alert_info(
          "{.val {tried_path}} returned {httr2::resp_status(resp)}; using bare path {.val {path}} instead ({httr2::resp_status(fallback_resp)})."
        )
        resp <- fallback_resp
      }
    }
  }

  status <- httr2::resp_status(resp)
  if (status >= 400) {
    url <- paste(.ob_base_url(), endpoint, path, sep = "/")
    gateway_hint <- if (status == 504) {
      c("i" = "HTTP 504 usually means the Azure Application Gateway in front of Posit Connect gave up waiting - this is an upstream infrastructure timeout, not something the {.arg timeout} argument here can fix. For bulk/unfiltered pulls, try a chunked bulk function (e.g. {.fn ob_community_data_bulk}) instead.")
    } else {
      character()
    }
    cli::cli_abort(c(
      "OneBenthicAPI request failed with HTTP status {status}.",
      "i" = "URL attempted: {url}",
      gateway_hint,
      "i" = "Check current parameters/paths at {.url {sprintf('%s/%s/__docs__/', .ob_base_url(), endpoint)}}"
    ))
  }

  .ob_parse_response(resp, format = format, destfile = destfile)
}

# Turn a parsed JSON listing response into a one-column tibble.
# jsonlite parses `{"areas": ["106/1", ...]}` into a *named list*, which
# would otherwise end up as a single list-cell. Unwrap it to one row per item.
.ob_listing_to_tibble <- function(out, col) {
  items <- if (is.data.frame(out)) {
    out[[1]]
  } else if (is.list(out) && length(out) >= 1) {
    if (length(out) == 1) out[[1]] else out
  } else {
    out
  }
  items <- unlist(items, use.names = FALSE)
  res <- tibble::tibble(value = as.character(items))
  names(res) <- col
  res
}

.ob_perform <- function(endpoint, path, query, timeout) {
  url <- paste(.ob_base_url(), endpoint, path, sep = "/")
  req <- httr2::request(url)
  if (length(query)) {
    req <- httr2::req_url_query(req, !!!query, .multi = "explode")
  }
  req <- httr2::req_timeout(req, timeout)
  req <- httr2::req_retry(req, max_tries = getOption("onebenthicr.retries", 2) + 1,
                           is_transient = \(resp) httr2::resp_status(resp) %in% c(429, 500, 502, 503, 504))
  req <- httr2::req_user_agent(req, "onebenthicr R package (https://github.com/CefasRepRes/onebenthicr)")
  req <- httr2::req_error(req, is_error = \(resp) FALSE)
  httr2::req_perform(req)
}

.ob_parse_response <- function(resp, format, destfile = NULL) {
  switch(format,
    raw = resp,
    file = {
      ctype <- httr2::resp_content_type(resp)
      ext <- if (grepl("tiff?", ctype)) ".tif" else if (grepl("json", ctype)) ".json" else ".bin"
      if (is.null(destfile)) destfile <- tempfile(fileext = ext)
      writeBin(httr2::resp_body_raw(resp), destfile)
      cli::cli_alert_success("Response saved to {.file {destfile}}")
      destfile
    },
    sf = {
      if (!requireNamespace("sf", quietly = TRUE)) {
        cli::cli_abort("Package {.pkg sf} is required for {.code format = \"sf\"}. Install it with {.code install.packages(\"sf\")}.")
      }
      txt <- httr2::resp_body_string(resp)
      sf::st_read(txt, quiet = TRUE)
    },
    csv = {
      txt <- httr2::resp_body_string(resp)
      if (!nzchar(trimws(txt))) {
        cli::cli_warn("OneBenthicAPI returned an empty CSV response for this query.")
        return(tibble::tibble())
      }
      out <- utils::read.csv(text = txt, stringsAsFactors = FALSE)
      tibble::as_tibble(out)
    },
    json = {
      txt <- httr2::resp_body_string(resp)
      if (!nzchar(trimws(txt))) {
        cli::cli_warn("OneBenthicAPI returned an empty response for this query.")
        return(tibble::tibble())
      }
      out <- jsonlite::fromJSON(txt, flatten = TRUE)
      if (is.data.frame(out)) {
        tibble::as_tibble(out)
      } else {
        out
      }
    }
  )
}
