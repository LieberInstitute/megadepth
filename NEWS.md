# megadepth 1.25.12

BUG FIXES

* Functions that run Megadepth no longer warn that Megadepth was found at two
locations when one of them is the temporary copy that `install_megadepth()`
downloads in non-interactive R sessions, such as when running `Rscript` or
rendering an R Markdown document. This happened when Megadepth was also
installed on the `PATH`. The temporary copy is still the one used.
* `install_megadepth()` now makes the functions that run Megadepth look for it
again. Before, they kept using the copy of Megadepth found the first time one
of them ran in the R session, so a copy downloaded later with
`install_megadepth(force = TRUE)` was not used until R was restarted.

# megadepth 1.25.11

DOCUMENTATION

* The documentation of `get_coverage()` and the vignette now explain that
`megadepth` does not have a function for loading the base-pair coverage data
from a BigWig file into R, and show how to do so with `rtracklayer::import.bw()`.
This addresses <https://github.com/LieberInstitute/megadepth/issues/5> asked by
@junjunlab.

# megadepth 1.25.10

SIGNIFICANT USER-VISIBLE CHANGES

* `read_coverage()`, and thus `get_coverage()`, now converts the 0-based start
positions from Megadepth to the 1-based start positions used in R and by
`GRanges` objects. Before, the start positions were 1 base pair to the left of
the original ones, as reported at
<https://github.com/LieberInstitute/megadepth/issues/4> by @Mchicken1988. Now
the ranges are the same as the ones from importing the BED file with
`rtracklayer::import()`. This did not affect the coverage values, which
Megadepth computes over the correct bases. `read_coverage_table()` still
returns the 0-based start positions, like in BED files.

# megadepth 1.25.9

BUG FIXES

* `read_coverage()`, and thus `get_coverage()`, now builds its `GRanges` output
with `GenomicRanges::makeGRangesFromDataFrame()` instead of
`GenomicRanges::GRanges()`. This avoids the `data.frame` to `GRanges` coercion
method, which other packages can replace with one that results in the error
"seqnames required". This fixes
<https://github.com/LieberInstitute/megadepth/issues/3> reported by
@amitjavilaventura.

# megadepth 1.25.8

MINOR IMPROVEMENTS

* `citation("megadepth")` now cites the published version of the Megadepth
paper in _Bioinformatics_ (<https://doi.org/10.1093/bioinformatics/btab152>)
instead of its bioRxiv pre-print.
* Fixed broken images and links in the README and the vignette. The Langmead lab
logo no longer exists, so they now use the Johns Hopkins logo. Abhinav Nellore
is no longer at OHSU, so they now link to his GitHub profile and no longer show
the OHSU logo.
* Added a favicon to the documentation website.

# megadepth 1.25.7

SIGNIFICANT USER-VISIBLE CHANGES

* Added Nicholas J. Eagles (@Nick-Eagles) as a contributor (`ctb`). Nick
helps maintain `megadepth`.

# megadepth 1.25.6

BUG FIXES

* The vignette no longer compares `get_coverage()` against
`derfinder::getRegionCoverage()` on Windows, since `rtracklayer` does not
support BigWig files on Windows. This fixes the vignette build failure on
Windows: "UCSC library operation failed".

# megadepth 1.25.5

SIGNIFICANT USER-VISIBLE CHANGES

* Leonardo Collado-Torres (@lcolladotor) is now the maintainer of `megadepth`.
Thank you David Zhang (@dzhang32) for creating and maintaining `megadepth`!
* Updated the documentation with `devtools::document()` using `roxygen2`
version 8.1.2.

# megadepth 1.25.4

NEW FEATURES

* `get_coverage()`, `bam_to_bigwig()`, and `bam_to_junctions()` gained the
`verbose` argument. Use `verbose = FALSE` to hide the progress messages that
Megadepth prints while it runs. These messages come from the Megadepth program
and not from R, so `suppressMessages()` cannot hide them. This addresses
<https://github.com/LieberInstitute/megadepth/issues/2> opened by
@doliv071.

# megadepth 1.25.3

BUG FIXES

* Fixed building the vignette and running the `get_coverage()` examples, which
failed with the Bioconductor 3.24 packages. They compare the coverage from
`get_coverage()` with the one from `derfinder::getRegionCoverage()`, and they
used the `value` column of the base-pair coverage data. That column no longer
has this name, so they now use the first column instead.

# megadepth 1.25.2

SIGNIFICANT USER-VISIBLE CHANGES

* `megadepth` now uses `cli` and `rlang` for its error, warning, and other
messages, following the tidyverse style. Errors now say which function you
called and what was wrong with your input. This follows
<https://github.com/lcolladotor/biocthis/issues/47>.

# megadepth 1.25.1

MINOR IMPROVEMENTS

* Updated the GitHub Actions workflow with `biocthis::use_bioc_github_action()`
from `biocthis` version 1.25.24, keeping the lines specific to `megadepth`.
* Added the R-universe GitHub Actions workflow with
`biocthis::use_bioc_runiverse_action()`. It runs the same build, check, and
`BiocCheck` steps that R-universe runs for Bioconductor packages. The `README`
now has two R-universe badges: one for the Bioconductor R-universe checks at
<https://bioc.r-universe.dev/megadepth> and one for the results of this workflow.
* The `URL` field of `DESCRIPTION` and the new `_pkgdown.yml` now include the
URL of the documentation website, <https://research.libd.org/megadepth/>, as
`pkgdown::check_pkgdown()` requires. `BugReports` and the links to the
Bioconductor support site now use the
`https://support.bioconductor.org/tag/megadepth` format.

# megadepth 1.3.3

SIGNIFICANT USER-VISIBLE CHANGES

* Make `install_megadepth` more transparent for users. Interactive sessions will 
now prompt users to agree to the install Megadepth at the printed locations. 

# megadepth 1.1.5

NEW FEATURES

* Added `process_junction_table` (an R-implementation of 
<https://github.com/ChristopherWilks/megadepth#junctions>) which parses the
output of `read_junction_table` into a STAR-compatible format.

# megadepth 0.99.0

NEW FEATURES

* Added a `NEWS.md` file to track changes to the package.
* Documentation website is now available at
<http://LieberInstitute.github.io/megadepth/>. It gets updated with every commit
on the master branch (bioc-devel) using GitHub Actions and pkgdown.
