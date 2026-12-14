#!/usr/bin/env bash

set -o errexit -o nounset -o pipefail
shopt -s nullglob
IFS=$'\n\t'
export LC_ALL=C TZ=UTC
unset CDPATH
umask u=rwx,go=rx

main() {
	local dependency template

	for dependency in cp treefmt whiskers; do
		if ! command -v "$dependency" >/dev/null; then
			printf '%s not found; run this script with: nix run .#generate\n' "$dependency" >&2
			exit 1
		fi
	done

	if [[ ! -f palette.json ]]; then
		printf '%s\n' 'palette.json not found; run this script from the repository root' >&2
		exit 1
	fi

	for template in templates/*.tera; do
		whiskers "$template" \
			--color-overrides palette.json \
			--overrides palette.json
	done

	cp 'themes/bat/Poisonbloom Dark.tmTheme' themes/yazi/poisonbloom-dark.yazi/tmtheme.xml
	cp 'themes/bat/Poisonbloom Light.tmTheme' themes/yazi/poisonbloom-light.yazi/tmtheme.xml

	treefmt --no-cache --walk filesystem themes
}

main "$@"
