#' Install Megadepth
#'
#' Download the appropriate Megadepth executable for your platform from Github
#' and try to copy it to a system directory so \pkg{megadepth} can run the
#' \command{megadepth} command.
#'
#' If this function is run in an non-interactive session such as \code{R CMD
#' Check}, it will install Megadepth to \code{tempdir()}. If this function is
#' run interactively, the user will be prompted to agree to allow Megadepth to
#' be installed at \code{Sys.getenv('APPDATA')} on Windows,
#' \file{~/Library/Application Support} on macOS, and \file{~/bin/} on other
#' platforms (such as Linux). If these directories are not writable, the package
#' directory \file{Megadepth} of \pkg{megadepth} will be used. If it still
#' fails, you have to install Megadepth by yourself and make sure it can be
#' found via the environment variable \code{PATH}.
#'
#' If you want to install Megadepth to a custom path, you can set the global
#' option \code{megadepth.dir} to a directory to store the Megadepth executable
#' before you call \code{install_megadepth()}, e.g.,
#' \code{options(megadepth.hugo.dir = '~/Downloads/Megadepth_1.0.4/')}.
#' This may be useful for you to use a specific
#' version of Megadepth for a specific project. You can set this option per
#' project, similar to how \code{blogdown.hugo.dir} is used for specifying
#' the directory for Hugo in the \pkg{blogdown} package..
#' See \href{https://bookdown.org/yihui/blogdown/global-options.html}{Section
#' 1.4 Global options} for details, or store a copy of Megadepth on a USB Flash
#' drive along with your project code.
#'
#' @param version A `character(`)` specifying the Megadepth version number,
#' e.g., \code{1.0.4}; the special value \code{latest} means the latest version
#' (fetched from Github releases).
#' @param force A `logical(1)` specifying whether to install megadepth even if
#' it has already been installed.
#'
#' @importFrom xfun is_windows is_macos same_path
#' @importFrom utils download.file file_test
#' @importFrom fs dir_exists
#' @export
#' @return Returns `NULL`. The main use is to install Megadepth.
#' @references
#' This function is based on blogdown::install_hugo() which is available from
#' <https://github.com/rstudio/blogdown/blob/master/R/install.R>.
#'
#' @examples
#'
#' ## Install megadepth
#' install_megadepth()
install_megadepth <- function(version = "latest", force = FALSE) {
    if (Sys.which("megadepth") != "" && !force) {
        cli::cli_inform(c(
            "i" = "It seems Megadepth has been installed.",
            "i" = "Use {.code force = TRUE} to reinstall or upgrade."
        ))
        return(invisible())
    }

    if (version == "latest") {
        version <- megadepth_latest()
        cli::cli_inform(c("i" = "The latest Megadepth version is {version}."))
    }

    base <- sprintf(
        "https://github.com/ChristopherWilks/megadepth/releases/download/%s/",
        version
    )

    exec_ext <- if (xfun::is_windows()) {
        ".exe"
    } else if (xfun::is_macos()) {
        "_macos"
    } else {
        ""
    }

    url <- paste0(base, "megadepth", exec_ext)
    exec_name <-
        ifelse(xfun::is_windows(), "megadepth.exe", "megadepth")
    exec <- file.path(tempdir(), exec_name)

    utils::download.file(url,
        destfile = exec,
        quiet = TRUE,
        mode = "wb"
    )

    if (!xfun::is_windows()) {
        Sys.chmod(exec, "0755")
    }

    ## Forget the path to Megadepth found before, so the new copy can be used
    find_megadepth(reset = TRUE)

    if (interactive()) {
        install_megadepth_bin(exec)
    } else {
        cli::cli_inform(c(
            "i" = "This is not an interactive session, so Megadepth has been
            installed temporarily to {.file {exec}}."
        ))
    }
}

megadepth_latest <- function() {
    h <- readLines("https://github.com/ChristopherWilks/megadepth/releases/latest",
        warn = FALSE
    )
    r <- '^.*?releases/tag/([0-9.]+[a-z]?)".*'
    version <- gsub(r, "\\1", grep(r, h, value = TRUE)[1])
    return(version)
}

install_megadepth_bin <- function(exec, call = rlang::caller_env()) {
    success <- FALSE
    dirs <- bin_paths()

    cli::cli_inform(c(
        "Megadepth will be installed at one of the following directories:
        {.file {dirs}}.",
        "i" = "Directories will be tried in order until Megadepth is
        successfully installed, or no directories remain.",
        "Would you like to proceed?"
    ))

    do_it <- utils::menu(c("Yes", "No")) == 1

    if (!do_it) {
        return(invisible())
    }

    for (destdir in dirs) {
        dir.create(destdir, showWarnings = FALSE)
        success <- file.copy(exec, destdir, overwrite = TRUE)
        if (success) {
            break
        }
    }
    if (!success) {
        cli::cli_abort(
            "Unable to install Megadepth to any of these directories:
            {.file {dirs}}.",
            call = call
        )
    }
    cli::cli_inform(c(
        "v" = "Megadepth has been installed to {.file {normalizePath(destdir)}}."
    ))
}

# obtain possible locations of the megadepth executable
bin_paths <- function(
        dir = "Megadepth",
        extra_path = getOption("megadepth.dir")) {
    if (xfun::is_windows()) {
        path <- Sys.getenv("APPDATA", "")
        path <- if (fs::dir_exists(path)) {
            file.path(path, dir)
        }
    } else if (xfun::is_macos()) {
        path <- "~/Library/Application Support"
        path <- if (fs::dir_exists(path)) file.path(path, dir)
        path <- c("/usr/local/bin", path)
    } else {
        path <- c("~/bin", "/snap/bin", "/var/lib/snapd/snap/bin")
    }
    path <- c(extra_path, path, pkg_file(dir, mustWork = FALSE))
    # remove empty paths potentially created by pkgfile
    path <- path[path != ""]
    # if not interactive, look for megadepth in the tempdir() for find_exec()
    if (!interactive()) {
        path <- c(tempdir(), path)
    }
    path
}

# find an executable from PATH, APPDATA, system.file(), ~/bin, etc
find_exec <- function(cmd, dir, info = "") {
    for (d in bin_paths(dir)) {
        exec <- if (xfun::is_windows()) {
            paste0(cmd, ".exe")
        } else {
            cmd
        }
        path <- file.path(d, exec)
        if (utils::file_test("-x", path)) {
            break
        } else {
            path <- ""
        }
    }
    path2 <- Sys.which(cmd)
    if (path == "" || xfun::same_path(path, path2)) {
        if (path2 == "") {
            ## 'info' is an optional hint formatted with cli
            cli::cli_abort(
                c("{.code {cmd}} not found.", "i" = info),
                call = NULL
            )
        }
        return(cmd) # do not use the full path of the command
    } else {
        ## Don't warn about the temporary copy that install_megadepth()
        ## downloads in non-interactive sessions: it's used on purpose and it's
        ## deleted when the R session ends.
        is_temp <- xfun::same_path(dirname(path), tempdir())
        if (path2 != "" && !is_temp) {
            cli::cli_warn(c(
                "Found {.code {cmd}} at {.file {path}} and {.file {path2}}.",
                "i" = "The former will be used. If you don't need both copies,
                you may delete or uninstall one."
            ))
        }
    }
    normalizePath(path)
}

find_megadepth <- local({
    path <- NULL # cache the path to megadepth
    function(reset = FALSE) {
        if (reset) {
            path <<- NULL
            return(invisible())
        }
        if (is.null(path)) {
            path <<- find_exec(
                cmd = "megadepth",
                dir = "Megadepth",
                info = "You can install it with {.fn megadepth::install_megadepth}."
            )
        }
        path
    }
})
