test_that("installation of the latest version works", {
    expect_message(
        megadepth::install_megadepth(force = TRUE),
        "has been installed"
    )
    expect_equal(
        find_exec("megadepth", "Megadepth"),
        find_megadepth()
    )
    expect_true(
        grepl(
            pattern = megadepth_cmd("--version", stdout = TRUE),
            paste("megadepth", megadepth_latest())
        )
    )
    expect_equal(
        megadepth_cmd("--version", stdout = TRUE),
        megadepth_shell(version = TRUE)
    )
})

test_that("find_exec() only warns about duplicate copies outside tempdir()", {
    skip_on_os("windows")

    ## Make a fake executable called 'cmd' at the 'dir' directory
    fake_exec <- function(dir, cmd) {
        dir.create(dir, showWarnings = FALSE, recursive = TRUE)
        exec <- file.path(dir, cmd)
        writeLines("#!/bin/sh", exec)
        Sys.chmod(exec, "0755")
        exec
    }
    on_path <- file.path(tempdir(), "find_exec_test", "on_path")
    other_dir <- file.path(tempdir(), "find_exec_test", "other_dir")
    old_path <- Sys.getenv("PATH")
    old_opts <- options(megadepth.dir = other_dir)
    Sys.setenv(PATH = paste(on_path, old_path, sep = .Platform$path.sep))
    on.exit({
        Sys.setenv(PATH = old_path)
        options(old_opts)
        unlink(file.path(tempdir(), "find_exec_test"), recursive = TRUE)
    })

    ## A copy in tempdir(), like the one from install_megadepth() in
    ## non-interactive sessions, plus a copy on the PATH: no warning
    temp_exec <- fake_exec(tempdir(), "fake_megadepth_temp")
    on.exit(unlink(temp_exec), add = TRUE)
    fake_exec(on_path, "fake_megadepth_temp")
    expect_no_warning(
        res <- find_exec("fake_megadepth_temp", "Megadepth")
    )
    expect_equal(res, normalizePath(temp_exec))

    ## Two installed copies in different directories: warn
    fake_exec(other_dir, "fake_megadepth_dup")
    fake_exec(on_path, "fake_megadepth_dup")
    expect_warning(
        find_exec("fake_megadepth_dup", "Megadepth"),
        "fake_megadepth_dup"
    )
})
