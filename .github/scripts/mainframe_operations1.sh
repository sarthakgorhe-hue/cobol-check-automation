#!/bin/sh
set -eu

zos_user=${ZOWE_USERNAME:-$(id -un)}
zos_user=$(printf '%s' "$zos_user" | tr '[:lower:]' '[:upper:]')
uss_user=$(printf '%s' "$zos_user" | tr '[:upper:]' '[:lower:]')

cd "/z/$uss_user/cobolcheck"

if ! command -v java >/dev/null 2>&1; then
    echo "Java is not on the USS PATH for the BPXBATCH job." >&2
    exit 1
fi

# Clear any previous output so a failed run cannot reuse stale source.
rm -f 'CC##99.CBL'

java -jar bin/cobol-check-0.2.19.jar -p NUMBERS

if [ ! -s 'CC##99.CBL' ]; then
    echo "COBOL Check did not generate CC##99.CBL." >&2
    exit 1
fi

target="//'${zos_user}.CBL(NUMTEST)'"
cp 'CC##99.CBL' "$target"
printf 'Generated NUMBERS test source copied to %s\n' "$target"
