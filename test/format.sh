#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT
cd "$workdir"
git init -q

# ファイル名の空白や改行を保持し、除外されたファイルは読み込まない。
mkdir node_modules
echo 'node_modules/' >.gitignore
echo 'invalid: [' >node_modules/ignored.yml
echo '{"v":1}' >$'line\nbreak.geojson'
echo 'a: [1,2]' >'a file.yaml'
bash "$root/scripts/action/format.sh"
grep -q '"v": 1' $'line\nbreak.geojson'
grep -qx 'invalid: \[' node_modules/ignored.yml

# 壊れた入力で途中の整形結果をステージしない。
before="$(git write-tree)"
echo 'invalid: [' >broken.yml
if bash "$root/scripts/action/format.sh"; then
	echo 'expected yq to fail' >&2
	exit 1
fi
test "$before" = "$(git write-tree)"

# 必ず出力が変わる場合は、回数の上限で失敗する。
mkdir bin
cat >bin/yq <<'SH'
#!/usr/bin/env bash
echo '# changed' >>"${!#}"
SH
chmod +x bin/yq
if PATH="$workdir/bin:$PATH" bash "$root/scripts/action/format.sh" >node_modules/format.log 2>&1; then
	echo 'expected unstable output to fail' >&2
	exit 1
fi
grep -q '10回' node_modules/format.log
