# awk -v repo=REPO -f merge-ini.awk TARGET REPO
# Merges the repo's INI file into the app's copy (TARGET, /dev/null when
# missing) and prints the result:
#   # managed by dotfiles
#   the repo's sections, in repo order, with repo values; keys the app
#   added to one of them follow its repo keys, in the app's order
#   # not managed by dotfiles
#   sections only the app has, as the app had them
# Keys before any section can't go below a header, so they always lead.
# Writes key=value with no spaces; other comments and blank lines are
# dropped. Fails on a line that is none of section, key=value, comment.
# POSIX awk only (macOS ships BSD awk).

function trim(s) {
	gsub(/^[ \t]+|[ \t]+$/, "", s)
	return s
}

# sections per file ("r" repo, "t" target) in first-seen order; "" holds
# keys before any section
function add_section(f, s) {
	if (!((f, s) in seen)) {
		seen[f, s] = 1
		sections[f, ++nsections[f]] = s
	}
}

function emit(line) {
	print line
	printed = 1
}

# a blank line between blocks, none at the top
function gap() {
	if (printed) print ""
}

function emit_keys(f, s, i, k) {
	for (i = 1; i <= nkeys[f, s]; i++) {
		k = keys[f, s, i]
		emit(k "=" values[f, s, k])
	}
}

# the app's keys in section s that the repo doesn't set
function emit_local_keys(s, i, k) {
	for (i = 1; i <= nkeys["t", s]; i++) {
		k = keys["t", s, i]
		if (!(("r", s, k) in values)) emit(k "=" values["t", s, k])
	}
}

FNR == 1 { section = "" }

{
	f = (FILENAME == repo) ? "r" : "t"
	sub(/\r$/, "")
}

/^[ \t]*([#;]|$)/ { next }

/^[ \t]*\[.*\][ \t]*$/ {
	section = trim($0)
	section = substr(section, 2, length(section) - 2)
	add_section(f, section)
	next
}

{
	eq = index($0, "=")
	if (eq == 0) {
		printf "merge-ini: %s:%d: not a section or key=value: %s\n", FILENAME, FNR, $0 > "/dev/stderr"
		failed = 1
		exit 1
	}
	key = trim(substr($0, 1, eq - 1))
	add_section(f, section)
	if (!((f, section, key) in values)) {
		nkeys[f, section]++
		keys[f, section, nkeys[f, section]] = key
	}
	values[f, section, key] = trim(substr($0, eq + 1))
}

END {
	if (failed) exit 1

	emit_keys("r", "")
	emit_local_keys("")

	header = 0
	for (i = 1; i <= nsections["r"]; i++) {
		s = sections["r", i]
		if (s == "") continue
		gap()
		if (!header) {
			emit("# managed by dotfiles")
			header = 1
		}
		emit("[" s "]")
		emit_keys("r", s)
		emit_local_keys(s)
	}

	header = 0
	for (i = 1; i <= nsections["t"]; i++) {
		s = sections["t", i]
		if (s == "" || (("r", s) in seen)) continue
		gap()
		if (!header) {
			emit("# not managed by dotfiles")
			header = 1
		}
		emit("[" s "]")
		emit_keys("t", s)
	}
}
