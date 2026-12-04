skip_known_issue <- function(issue) {
  if (nzchar(Sys.getenv("DGM_RUN_KNOWN_ISSUES"))) {
    return(invisible())
  }
  testthat::skip(paste("Known issue:", issue))
}
