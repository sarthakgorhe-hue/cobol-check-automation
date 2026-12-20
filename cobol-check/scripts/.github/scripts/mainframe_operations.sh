#!/bin/sh
set -eu

ZOWE_USERNAME=${ZOWE_USERNAME:-$(id -un | tr '[:lower:]' '[:upper:]')}
uss_user=$(printf '%s' "$ZOWE_USERNAME" | tr '[:upper:]' '[:lower:]')

cd "/z/$uss_user/cobolcheck"

# Clear the previous generated file so a retry can't copy stale source.
rm -f 'CC##99.CBL'
java -jar bin/cobol-check-0.2.19.jar -p NUMBERS
test -s 'CC##99.CBL'
cp 'CC##99.CBL' "//'${ZOWE_USERNAME}.CBL(NUMTEST)'"
