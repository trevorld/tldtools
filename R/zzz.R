#' @importFrom cli cli_abort cli_inform cli_warn
#' @importFrom dplyr .data
NULL

tld_file <- function(filename) system.file("config", filename, package = "tldtools")

are_files_same <- function(local_file, stored_file = basename(local_file)) {
	tools::md5sum(local_file) == tools::md5sum(tld_file(stored_file))
}

check_file <- function(local_file) {
	if (!file.exists(local_file)) {
		c("x" = paste0("`", local_file, "` does not exist"))
	} else if (!are_files_same(local_file)) {
		c("x" = paste0("`", local_file, "` is different from the one provided by {{tldtools}}"))
	} else {
		c("v" = paste0("`", local_file, "` is as expected"))
	}
}

check_Rbuildignore <- function(patterns) {
	message <- character(0L)
	if (file.exists(".Rbuildignore")) {
		rbi <- readLines(".Rbuildignore")
		for (pattern in patterns) {
			if (!(pattern %in% rbi)) {
				message <- c(message, "x" = paste0("`", pattern, "` not in `.Rbuildignore`"))
			}
		}
		if (!length(message)) {
			message <- c(message, "v" = "Expected patterns in `.Rbuildignore`")
		}
	} else {
		message <- c(message, "x" = "`.Rbuildignore` does not exist")
	}
	message
}

# `git mv` if possible else fall back to a plain rename
git_mv <- function(from, to) {
	# Compare against the directory listing so that a case-only rename
	# still works on case-insensitive filesystems
	if (basename(to) %in% list.files(dirname(to), all.files = TRUE)) {
		cli_warn(c(
			"Not renaming {.file {from}} since {.file {to}} already exists",
			"i" = "Merge or delete {.file {from}} by hand"
		))
		return(invisible(NULL))
	}
	status <- system2("git", c("mv", shQuote(from), shQuote(to)), stdout = FALSE, stderr = FALSE)
	if (status != 0L && !file.rename(from, to)) {
		cli_abort("Failed to rename {.file {from}} to {.file {to}}")
	}
	invisible(NULL)
}
