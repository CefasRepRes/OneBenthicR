.onLoad <- function(libname, pkgname) {
  op <- options()
  op.onebenthicr <- list(
    onebenthicr.base_url = "https://rconnect.cefas.co.uk",
    onebenthicr.timeout  = 120,
    onebenthicr.retries  = 2
  )
  toset <- !(names(op.onebenthicr) %in% names(op))
  if (any(toset)) options(op.onebenthicr[toset])
  invisible()
}
