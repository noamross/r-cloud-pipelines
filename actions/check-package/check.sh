#!/usr/bin/env bash
# Run by action.yml. Checks the package in $DIR and leaves the results in $RUNNER_TEMP/r-check.
# $ERROR_ON is the mildest finding that fails: note, warning or error.
set -euo pipefail

export NOT_CRAN=${NOT_CRAN:-true}
export _R_CHECK_CRAN_INCOMING_=${_R_CHECK_CRAN_INCOMING_:-false}
export _R_CHECK_FORCE_SUGGESTS_=${_R_CHECK_FORCE_SUGGESTS_:-false}
export _R_CHECK_SYSTEM_CLOCK_=${_R_CHECK_SYSTEM_CLOCK_:-false}
export _R_CHECK_TESTS_NLINES_=${_R_CHECK_TESTS_NLINES_:-0} # show the whole output of failed tests
# R complains if it cannot check the size of PDF files in inst/doc, before 4.6 even if there are none. The
# program `test` stands in for what is missing: it makes no smaller file, so R has nothing to say. R also asks
# qpdf for its version and stops at an answer that it cannot read. `test --version` prints nothing.
if ! command -v "${R_QPDF:-qpdf}" >/dev/null; then
  echo "qpdf is not installed: the size of PDF files in inst/doc is not checked"
  export R_QPDF=test
fi
if ! command -v "${R_GSCMD:-${GSC:-gs}}" >/dev/null && ! command -v gswin64c >/dev/null && ! command -v gswin32c >/dev/null; then
  echo "Ghostscript is not installed: the size of figures in PDF files in inst/doc is not checked"
  export R_GSCMD=test
fi

package=$(cd "$DIR" && pwd)
rm -rf "$RUNNER_TEMP/r-check"
mkdir "$RUNNER_TEMP/r-check"
cd "$RUNNER_TEMP/r-check"
R CMD build --no-manual "$package"
R CMD check --no-manual --as-cran ./*.tar.gz || true # its log says how it ended
status=$(sed -n 's/^Status: //p' ./*.Rcheck/00check.log | tr -d '\r')
echo "status=$status" >>"$GITHUB_OUTPUT"
echo "- $RUNNER_OS, $(Rscript --vanilla -e 'cat(R.version.string)'): ${status:-the check broke off}" >>"$GITHUB_STEP_SUMMARY"

case $ERROR_ON in
note) allowed='^OK$' ;;
warning) allowed='^(OK|[0-9]+ NOTEs?)$' ;;
error) allowed='^(OK|([0-9]+ WARNINGs?)?(, )?([0-9]+ NOTEs?)?)$' ;;
*) echo "::error::error-on must be note, warning or error, not '$ERROR_ON'" && exit 1 ;;
esac
if [ -z "$status" ] || ! [[ $status =~ $allowed ]]; then
  echo "::error::R CMD check: ${status:-broke off}"
  exit 1
fi
