#!/usr/bin/env bash
# Lints the quickshell QML config with qmllint; any warning fails.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# on Arch, /usr/bin/qmllint is Qt 5's; Qt 6's lives in Qt's bin dir
qmllint=""
if [[ -x /usr/lib/qt6/bin/qmllint ]]; then
	qmllint=/usr/lib/qt6/bin/qmllint
else
	qmllint="$(command -v qmllint6 || command -v qmllint || true)"
fi
# Qt 5's reports "qmllint 1.0", Qt 6's its Qt version
if [[ -z "$qmllint" || "$("$qmllint" --version)" != *'qmllint 6.'* ]]; then
	echo "==> Qt 6 qmllint not found, skipping QML lint (Arch: qt6-declarative)"
	exit 0
fi

# lint a copy laid out as quickshell's import tree: the config is module `qs`
# and each subfolder `qs.<folder>`, every one with a generated qmldir so
# qmllint knows the singletons and `import qs.widgets` resolves (quickshell
# registers all of this itself at runtime)
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
src="$ROOT/config/quickshell"
while IFS= read -r dir; do
	rel="${dir#"$src"}"
	rel="${rel#/}"
	dst="$tmp/qs${rel:+/$rel}"
	mkdir -p "$dst"
	# .js too: QML imports those by relative path
	find "$dir" -maxdepth 1 \( -name '*.qml' -o -name '*.js' \) -exec cp {} "$dst/" \;
	{
		echo "module qs${rel:+.${rel//\//.}}"
		for f in "$dst"/*.qml; do
			[[ -e "$f" ]] || continue
			name="$(basename "$f" .qml)"
			if grep -q '^pragma Singleton' "$f"; then
				echo "singleton $name 1.0 $name.qml"
			else
				echo "$name 1.0 $name.qml"
			fi
		done
	} >"$dst/qmldir"
done < <(find "$src" -type d)

# quickshell's type info, rebuilt as a flat import tree qmllint can read on its
# own terms. Quickshell ships public modules (Quickshell.Hyprland) as empty
# shells that re-export internal ones (Quickshell.Hyprland._Ipc) through qmldir
# `import` lines, and Qt 6.12.1's qmllint no longer follows those. So each
# public module gets a generated qmldir listing its own type files plus those
# of the modules it re-exports, with their exports renamed to its URI, and
# explicit depends (submodules never declare `depends Quickshell`).
# Plugin/prefer lines are dropped: qmllint only needs the type files.
#
# three more upstream gaps are patched (each patch skips itself once fixed):
# - Edges::Flags is never registered (missing Q_FLAG_NS)
# - since 0.3.2, module qmltypes stub other modules' types (PopupAnchor,
#   UntypedObjectModel) as opaque, memberless components that shadow the real
#   ones; only stubs with a real definition elsewhere are dropped
# - some property types name namespaced types unqualified, so they don't
#   resolve (Bluetooth.defaultAdapter)
# upstream fix for the missing type info, open as of 2026-10:
# https://github.com/quickshell-mirror/quickshell/pull/1220
qt_qml="$(cd "$(dirname "$qmllint")/../qml" 2>/dev/null && pwd || echo /usr/lib/qt6/qml)"
qs_types="$qt_qml/Quickshell"

# qmldir_values FILE KEY... - the values of every `KEY value` line in a qmldir
qmldir_values() {
	local file="$1"
	shift
	local key
	for key in "$@"; do
		sed -n "s/^$key \([^ ]*\).*/\1/p" "$file"
	done
}

# flatten_qs_module QMLDIR - writes the flat copy of one public module
flatten_qs_module() {
	local src_qmldir="$1"
	local module
	module="$(qmldir_values "$src_qmldir" module)"
	local dst="$tmp/imports/${module//.//}"
	mkdir -p "$dst"

	local -a merged=("$module")
	mapfile -t -O 1 merged < <(qmldir_values "$src_qmldir" import 'optional import' 'default import' | sort -u)

	local -A depends=([QtQuick]=1)
	[[ "$module" != Quickshell ]] && depends[Quickshell]=1
	local m types
	{
		echo "module $module"
		for m in "${merged[@]}"; do
			local qmldir="$qt_qml/${m//.//}/qmldir"
			if [[ ! -f "$qmldir" ]]; then
				echo "qmllint: $module re-exports $m, which has no $qmldir" >&2
				return 1
			fi
			while IFS= read -r types; do
				sed "s|\"${m//./\\.}/|\"$module/|g" "$(dirname "$qmldir")/$types" >"$dst/$types"
				echo "typeinfo $types"
			done < <(qmldir_values "$qmldir" typeinfo)
			# components written in QML: `[singleton|internal] Name version File.qml`
			local line file
			while IFS= read -r line; do
				file="${line##* }"
				cp "$(dirname "$qmldir")/$file" "$dst/$file"
				echo "$line"
			done < <(grep -E '^((singleton|internal) )?[A-Z][A-Za-z0-9_]* [0-9.]+ [^ ]+\.(qml|js)$' "$qmldir")
			while IFS= read -r dep; do
				depends[$dep]=1
			done < <(qmldir_values "$qmldir" depends)
		done
		for m in "${merged[@]}"; do
			unset 'depends[$m]'
		done
		for m in "${!depends[@]}"; do
			echo "depends $m"
		done
	} >"$dst/qmldir"
}

if [[ -d "$qs_types" ]]; then
	while IFS= read -r qmldir; do
		# internal modules (a `_Name` segment) are merged into the public ones
		[[ "$(qmldir_values "$qmldir" module)" == *._* ]] && continue
		flatten_qs_module "$qmldir"
	done < <(find "$qs_types" -name qmldir)

	core="$tmp/imports/Quickshell/quickshell-core.qmltypes"
	if ! grep -q 'isFlag: true' < <(grep -A12 'name: "Edges"$' "$core"); then
		sed "/name: \"Edges\"\$/r $ROOT/test/qml-shims/edges-flags.qmltypes" "$core" >"$core.tmp"
		mv "$core.tmp" "$core"
	fi
	# real definitions are multi-line, so their name sits on its own line
	grep -rh '^        name: "' "$tmp/imports/Quickshell" --include='*.qmltypes' |
		sed 's/^ *name: "\(.*\)"$/\1/' | sort -u >"$tmp/qs-types"
	while IFS= read -r name; do
		echo "/^ *Component { isTypeOpaque: true; name: \"$name\";/d"
	done <"$tmp/qs-types" >"$tmp/patch-types.sed"
	# property and parameter types name namespaced types unqualified
	# ("BluetoothAdapter" for qs::bluetooth::BluetoothAdapter), so qualify
	# every short name that is unambiguous and not itself a type
	awk '
		!/::/ { plain[$0] = 1; next }
		{ short = $0; sub(/.*::/, "", short); count[short]++; full[short] = $0 }
		END {
			for (s in count)
				if (count[s] == 1 && !(s in plain))
					printf "s/\\([tT]ype: \\)\"%s\"/\\1\"%s\"/g\n", s, full[s]
		}
	' "$tmp/qs-types" >>"$tmp/patch-types.sed"
	while IFS= read -r types; do
		sed -f "$tmp/patch-types.sed" "$types" >"$types.tmp"
		mv "$types.tmp" "$types"
	done < <(find "$tmp/imports/Quickshell" -name '*.qmltypes')
fi

mapfile -t files < <(find "$tmp/qs" -name '*.qml')
echo "==> Running qmllint on ${#files[@]} file(s)"
# --bare: otherwise Qt's import dir wins over -I and bypasses the patch.
# Disabled, false positives only:
# - uncreatable-type: quickshell's windows are marked uncreatable
# - signal-handler-parameters: Qt enums missing from the type files
(cd "$tmp/qs" && "$qmllint" --max-warnings 0 \
	--bare -I "$tmp" -I "$tmp/imports" -I "$qt_qml" \
	--uncreatable-type disable \
	--signal-handler-parameters disable \
	"${files[@]}")

# the sddm theme, assembled like its install (os/arch/core.yaml): the theme
# folder plus the screen components it shares with quickshell.
# SDDM passes its API as root context properties (GreeterApp.cpp), which
# qmllint can't see, so the theme's own files are linted against the typed
# SddmContext singleton (test/qml-shims/SddmGreeter): each bare use of a
# context property becomes `SddmContext.<name>`. Already-qualified names
# (`x.config`) are left alone; the second pass catches adjacent matches.
sddm="$tmp/sddm"
mkdir -p "$sddm"
context='sddm|userModel|sessionModel|screenModel|keyboard|config|primaryScreen'
qualify="s/(^|[^.A-Za-z0-9_\$])($context)([^A-Za-z0-9_\$]|\$)/\1SddmContext.\2\3/g"
for f in "$ROOT/config/sddm/theme/"*.qml; do
	sed -E -e '0,/^import /s//import SddmGreeter\nimport /' -e "$qualify" -e "$qualify" "$f" >"$sddm/$(basename "$f")"
done
cp "$ROOT/config/quickshell/Backdrop.qml" "$ROOT/config/quickshell/PasswordField.qml" "$sddm/"
echo "==> Running qmllint on the sddm theme"
(cd "$sddm" && "$qmllint" --max-warnings 0 -I "$ROOT/test/qml-shims" "$sddm/"*.qml)
echo "==> qmllint passed"
