#!/usr/bin/env bash
set -eo pipefail

previous_tree="$(git write-tree)"

for _ in {1..10}; do
	find . -type f \( -name '*.json' -o -name '*.geojson' -o -name '*.yaml' -o -name '*.yml' \) -not -path './node_modules/*' -print0 |
		while IFS= read -r -d '' file; do
			case "$file" in
			*.json | *.geojson) yq -i -o json "$file" ;;
			*) yq -i "$file" ;;
			esac
		done
	git add -A
	current_tree="$(git write-tree)"
	if [[ "$current_tree" == "$previous_tree" ]]; then
		exit 0
	fi
	previous_tree="$current_tree"
done

echo "::error::10回整形しても差分が安定しませんでした。" >&2
exit 1
