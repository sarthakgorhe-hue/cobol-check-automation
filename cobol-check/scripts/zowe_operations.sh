#!/bin/sh
set -eu

cd "/z/$(printf '%s' "$ZOWE_USERNAME" | tr '[:upper:]' '[:lower:]')/cobolcheck"
java -jar bin/cobol-check-0.2.19.jar -p NUMBERS
test -s 'CC##99.CBL'
cp 'CC##99.CBL' "//'${ZOWE_USERNAME}.CBL(NUMTEST)'"
