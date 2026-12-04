#' Fetch data in chunks over a year range and stitch results together
#'
#' Internal helper used by [ob_community_data_bulk()] and
#' [ob_sediment_data_bulk()] (and available for any future bulk wrapper).
#' Splits `years` into groups of `chunk_size`, calls `fetch_fn` once per
#' group via the endpoint's working filtered path, and row-binds the
#' results - avoiding unfiltered/`_no_filters` pulls, which can trigger an
#' upstream Azure Application Gateway 504 Gateway Time-out on large pulls
#' (a failure that occurs *before* the request reaches this package's
#' client, so it cannot be worked around with a client-side `timeout`).
#'
#' @param fetch_fn A function with signature `function(year, ..., timeout)`
#'   that fetches a single chunk (typically a thin closure wrapping an
#'   existing `ob_*_data()` wrapper).
#' @param years Integer vector of all years to retrieve.
#' @param chunk_size Integer; number of years to request per call.
#' @param label Character; used in the progress bar message.
#' @param ... Additional arguments forwarded to `fetch_fn` for every chunk.
#' @param timeout Per-chunk request timeout in seconds.
#'
#' @return A [tibble::tibble] with all chunks row-bound together. Chunks
#'   that fail after retries are skipped with a warning rather than
#'   aborting the whole pull, so partial results are still returned.
#' @keywords internal
#' @noRd
.ob_fetch_chunked <- function(fetch_fn, years, chunk_size, label, ..., timeout) {
  if (chunk_size < 1) cli::cli_abort("{.arg chunk_size} must be >= 1.")
  years <- sort(unique(as.integer(years)))
  chunks <- split(years, ceiling(seq_along(years) / chunk_size))
  n <- length(chunks)

  results <- vector("list", n)
  cli::cli_progress_bar(name = label, total = n, format = paste0(
    label, " {cli::pb_bar} {cli::pb_current}/{cli::pb_total} chunks | ETA: {cli::pb_eta}"
  ))
  for (i in seq_len(n)) {
    yrs <- chunks[[i]]
    label_range <- if (length(yrs) > 1) paste0(min(yrs), "-", max(yrs)) else as.character(yrs)
    results[[i]] <- tryCatch(
      fetch_fn(year = yrs, ..., timeout = timeout),
      error = function(e) {
        cli::cli_warn("Chunk {i}/{n} (years {label_range}) failed and was skipped: {conditionMessage(e)}")
        tibble::tibble()
      }
    )
    cli::cli_progress_update()
  }
  cli::cli_progress_done()

  keep <- Filter(function(x) is.data.frame(x) && ncol(x) > 0 && nrow(x) > 0, results)
  if (!length(keep)) {
    cli::cli_warn("No data returned for any chunk across {min(years)}-{max(years)}.")
    return(tibble::tibble())
  }

  out <- dplyr::bind_rows(keep)
  tibble::as_tibble(out)
}
