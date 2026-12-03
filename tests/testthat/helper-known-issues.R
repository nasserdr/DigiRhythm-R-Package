skip_known_issue <- function(pr) {
  testthat::skip(paste("Known issue, fixed in PR", pr))
}
