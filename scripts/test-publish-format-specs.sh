#!/usr/bin/env bash
# Tests scripts/publish-format-specs.sh with a stand-in `az` that uploads
# nothing and records each call, against small fixtures in a temporary folder.
# The real artifact is never read and no credential is used.
#
# Usage (from the repository root):
#   ./scripts/test-publish-format-specs.sh
set -euo pipefail

SCRIPT="$(cd "$(dirname "$0")" && pwd)/publish-format-specs.sh"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/bin"
cat >"$WORK/bin/az" <<'AZ'
#!/usr/bin/env bash
# The stand-in: `blob exists` answers $FAKE_EXISTS; an upload records its blob name;
# a batch records its source folder and destination.
args=("$@"); name=""; source=""; dest=""
for ((i = 0; i < ${#args[@]}; i++)); do
	case "${args[i]}" in
		--name) name="${args[i + 1]}" ;;
		-s | --source) source="${args[i + 1]}" ;;
		--destination-path) dest="${args[i + 1]}" ;;
	esac
done
case "$1 $2 $3" in
	"storage blob exists") echo "${FAKE_EXISTS:-false}" ;;
	"storage blob upload") echo "upload $name" >>"$FAKE_LOG" ;;
	"storage blob upload-batch")
		[[ " $* " == *" --overwrite false "* ]] || { echo "upload-batch without --overwrite false" >&2; exit 9; }
		echo "batch $source $dest" >>"$FAKE_LOG" ;;
	*) echo "unexpected az call: $*" >&2; exit 9 ;;
esac
AZ
chmod +x "$WORK/bin/az"

failures=0
fail() { echo "FAIL: $1"; failures=$((failures + 1)); }
pass() { echo "ok   $1"; }

# A fixture: one released document, one 31 document and its folder.
# $1 is the folder, $2 the spec-versions.json to write there.
fixture() {
	mkdir -p "$1/v31/schemas"
	echo "# 30" >"$1/package-format-v30.md"
	echo "# 31" >"$1/package-format-v31.md"
	echo "{}" >"$1/v31/sentences.json"
	echo "{}" >"$1/v31/schemas/a.schema.json"
	echo "licence" >"$1/LICENSE"
	printf '%s\n' "$2" >"$1/spec-versions.json"
}

# Runs the script in $1 and leaves the log in $1/log; prints nothing, returns its exit code.
run() {
	: >"$1/log"
	(cd "$1" && PATH="$WORK/bin:$PATH" FAKE_LOG="$1/log" FAKE_EXISTS="${FAKE_EXISTS:-false}" \
		bash "$SCRIPT" testaccount >/dev/null 2>"$1/err")
}

# 1. Today's shape: 31 under `preview`, with its document and its folder.
A="$WORK/preview"
fixture "$A" '{"version": "v2026.12.1", "supported": [30], "documents": {"30": "package-format-v30.md"},
  "preview": {"31": {"document": "package-format-v31.md", "directory": "v31"}}}'
if run "$A"; then
	grep -qx "upload v2026.12.1/package-format-v30.md" "$A/log" && pass "preview: a released document is uploaded" \
		|| fail "preview: package-format-v30.md was not uploaded"
	grep -qx "upload v2026.12.1/package-format-v31.md" "$A/log" && pass "preview: the 31 document is uploaded" \
		|| fail "preview: package-format-v31.md was not uploaded"
	grep -qx "batch v31 v2026.12.1/v31" "$A/log" && pass "preview: the v31 folder is uploaded under the version" \
		|| fail "preview: the v31 folder was not uploaded as v2026.12.1/v31"
	[[ "$(tail -n 2 "$A/log" | head -n 1)" == "upload v2026.12.1/spec-versions.json" ]] \
		&& pass "preview: the index is uploaded after every file" || fail "preview: the index is not second to last"
	[[ "$(tail -n 1 "$A/log")" == "upload latest.json" ]] && pass "preview: latest.json moves last" \
		|| fail "preview: latest.json is not last"
else
	fail "preview: the script failed: $(cat "$A/err")"
fi

# 2. The shape after the bump: 31 among the documents, its folder under `directories`.
B="$WORK/released"
fixture "$B" '{"version": "v2026.12.2", "supported": [30, 31],
  "documents": {"30": "package-format-v30.md", "31": "package-format-v31.md"},
  "directories": {"31": "v31"}, "preview": {}}'
if run "$B"; then
	grep -qx "upload v2026.12.2/package-format-v31.md" "$B/log" && pass "directories: the 31 document is uploaded" \
		|| fail "directories: package-format-v31.md was not uploaded"
	[[ "$(grep -c '^batch v31 v2026.12.2/v31$' "$B/log")" == 1 ]] && pass "directories: the v31 folder is uploaded once" \
		|| fail "directories: the v31 folder was not uploaded exactly once"
else
	fail "directories: the script failed: $(cat "$B/err")"
fi

# 3. A folder the index names but the checkout lacks: refused before anything is uploaded.
C="$WORK/missing"
fixture "$C" '{"version": "v2026.12.3", "supported": [30], "documents": {"30": "package-format-v30.md"},
  "preview": {"31": {"document": "package-format-v31.md", "directory": "v32"}}}'
if run "$C"; then
	fail "missing folder: the script succeeded"
else
	[[ ! -s "$C/log" ]] && pass "missing folder: refused, and nothing uploaded" \
		|| fail "missing folder: refused after uploading: $(tr '\n' ' ' <"$C/log")"
fi

# 4. A version already published: refused, nothing uploaded.
D="$WORK/published"
fixture "$D" '{"version": "v2026.11.3", "supported": [30], "documents": {"30": "package-format-v30.md"},
  "preview": {"31": {"document": "package-format-v31.md", "directory": "v31"}}}'
if FAKE_EXISTS=true run "$D"; then
	fail "published: the script succeeded"
else
	[[ ! -s "$D/log" ]] && grep -q "already published" "$D/err" && pass "published: refused, and nothing uploaded" \
		|| fail "published: $(cat "$D/err") / $(tr '\n' ' ' <"$D/log")"
fi

if ((failures)); then echo "$failures failure(s)"; exit 1; fi
echo "all passed"
