#' Check file names
#'
#' `check_filenames()` checks that all R files use `.R` extension instead of `.r`,
#' that there is no `raw-data` directory (use `data-raw` instead),
#' and that there is no `tests/run-all.R` `{testthat}` test script (use `tests/testthat.R` instead).
#' @examples
#' \dontrun{
#'   check_filenames()
#' }
#' @return `NULL` invisibly.  As a side effect prints a message.
#' @seealso [use_tld_filenames()]
#' @export
check_filenames <- function() {
	stopifnot(file.exists("DESCRIPTION"))

	r_files <- list.files(".", pattern = "\\.r$", recursive = TRUE)
	if (length(r_files)) {
		msg_r <- c("x" = "{length(r_files)} R files use an `.r` extension instead of `.R`")
	} else {
		msg_r <- c("v" = "All R files use `.R` extension")
	}

	if (dir.exists("raw-data")) {
		msg_dir <- c("x" = "Directory `raw-data` exists, use `data-raw` instead")
	} else {
		msg_dir <- c("v" = "No `raw-data` directory found")
	}

	run_all <- run_all_files()
	if (length(run_all)) {
		msg_tests <- c("x" = "File {.file {run_all}} exists, use {.file tests/testthat.R} instead")
	} else {
		msg_tests <- c("v" = "No `tests/run-all.R` testthat script found")
	}

	cli_inform(c(msg_r, msg_dir, msg_tests), class = "tldtools_check_filenames")
	invisible(NULL)
}

#' Fix file names
#'
#' `use_tld_filenames()` renames all R files ending with `.r` to use `.R` instead
#' and renames a `{testthat}` `tests/run-all.R` test script to `tests/testthat.R`.
#' @examples
#' \dontrun{
#'   use_tld_filenames()
#' }
#' @return `NULL` invisibly.  As a side effect renames files and,
#'   if any `.r` files were renamed, runs `devtools::document()`.
#' @seealso [check_filenames()]
#' @export
use_tld_filenames <- function() {
	stopifnot(file.exists("DESCRIPTION"))

	r_files <- list.files(".", pattern = "\\.r$", recursive = TRUE, full.names = TRUE)
	R_files <- sub("\\.r$", ".R", r_files)
	for (i in seq_along(r_files)) {
		git_mv(r_files[i], R_files[i])
	}

	for (run_all in run_all_files()) {
		git_mv(run_all, "tests/testthat.R")
	}

	if (length(r_files)) {
		devtools::document()
	}

	invisible(NULL)
}

# `tests/run-all.R` (or `tests/run-all.r`) if it exists and is a {testthat} runner
run_all_files <- function() {
	files <- list.files("tests", pattern = "^run-all\\.[rR]$", full.names = TRUE)
	Filter(function(f) any(grepl("testthat", readLines(f, warn = FALSE), fixed = TRUE)), files)
}
