#!/usr/bin/env bash
set -euo pipefail

: "${ZOWE_OPT_USER:?Set the ZOWE_USERNAME repository secret}"
: "${ZOWE_OPT_PASSWORD:?Set the ZOWE_PASSWORD repository secret}"

src=cobol-check/vs-code-extension/Cobol-check
target="/z/${ZOWE_OPT_USER,,}/cobolcheck"
hlq=${ZOWE_OPT_USER^^}
program="$RUNNER_TEMP/check/CC##99.CBL"
test -s "$program"

if ! zowe zos-files list uss-files "$target" >/dev/null; then
  zowe zos-files create uss-directory "$target"
fi

zowe zos-files upload dir-to-uss "$src" "$target" \
  --recursive --binary-files "cobol-check-0.2.19.jar"
zowe zos-files upload file-to-uss NUMBERS.JCL "$target/NUMBERS.JCL"
zowe zos-files upload file-to-data-set "$program" "$hlq.CBL(NUMTEST)"
zowe zos-files upload file-to-data-set NUMBERS.JCL "$hlq.JCL(NUMBERS)"
