#!/usr/bin/env bash
set -eo pipefail

current_diff=""

for _ in $(seq 10); do
	# yq -iは1ファイルずつ実行し、途中の失敗をgit addの前に検出する。
	find . -type f \( -name '*.json' -o -name '*.geojson' -o -name '*.yaml' -o -name '*.yml' \) -not -path './node_modules/*' -print0 |
		while IFS= read -r -d '' file; do
			case "$file" in
			*.json | *.geojson) yq -i -o json "$file" ;;
			*) yq -i "$file" ;;
			esac
		done
	git add -A
	previous_diff="$current_diff"
	current_diff="$(git diff --cached)"
	if diff -u <(echo "$previous_diff") <(echo "$current_diff"); then
		exit 0
	fi
done

echo "::error::10回整形しても差分が安定しませんでした。" >&2
exit 1
