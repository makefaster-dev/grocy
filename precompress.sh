#!/bin/bash

# Pre-generates brotli (.br) and gzip (.gz) siblings for all static text assets
# below public/, so the webserver can serve them without compressing at runtime
# (see the rules in public/.htaccess for Apache; for nginx use gzip_static/brotli_static).
#
# Run this after installing/updating Composer & Yarn dependencies.

set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")/public"

find . -type f \( \
	-name '*.css' -o \
	-name '*.js' -o \
	-name '*.mjs' -o \
	-name '*.svg' -o \
	-name '*.json' -o \
	-name '*.txt' -o \
	-name '*.map' \
\) -print0 | while IFS= read -r -d '' file; do
	if [ ! -f "$file.br" ] || [ "$file" -nt "$file.br" ]; then
		if command -v brotli > /dev/null 2>&1; then
			brotli --force --best --output="$file.br" -- "$file"
		fi
	fi

	if [ ! -f "$file.gz" ] || [ "$file" -nt "$file.gz" ]; then
		gzip --force --best --keep "$file"
	fi
done
