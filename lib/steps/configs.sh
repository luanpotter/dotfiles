#!/usr/bin/env bash

# config_entries MANIFEST - prints one "name<TAB>path<TAB>mode" line per
# config target. A module's config is a path (mode link), a {path, mode}
# object, or a list of either:
#   config: ~/.config/foo
#   config:
#     - ~/.config/foo/foo.conf
#     - path: ~/.config/foo/state.json
#       mode: merge
config_entries() {
	printf '%s\n' "$1" | yq -r '
		.modules[] | select(.config) | .name as $name | .config
		| (if type == "array" then .[] else . end)
		| (if type == "string" then {path: .} else . end)
		| [$name, .path, (.mode // "link")] | @tsv
	'
}

# step_configs puts config/<name> at each config target, per its mode:
#   link (default)  symlink target → config/<name>
#   merge           merge the repo file into target, repo keys win (see
#                   config_merge); for apps that write their own keys into it
# Returns count of changes.
step_configs() {
	local manifest="$1"
	log_verbose_info "configs: checking configs"

	local entries
	if ! entries="$(config_entries "$manifest")"; then
		log_error "configs: failed to read config entries from manifest"
		return 1
	fi

	local -a names=()
	local -a targets=()
	local -a modes=()
	while IFS=$'\t' read -r name target mode; do
		[[ -n "$name" ]] || continue
		names+=("$name")
		targets+=("$target")
		modes+=("$mode")
	done <<<"$entries"

	local pending=0
	for i in "${!names[@]}"; do
		local name="${names[$i]}"
		local target="${targets[$i]}"
		local mode="${modes[$i]}"

		if [[ "$mode" != link && "$mode" != merge ]]; then
			log_error "configs: $name has unknown config mode '$mode' (link or merge), skipping"
			continue
		fi

		if ! module_installs_here "$manifest" "$name"; then
			log_verbose "configs: $name installs nothing on $DOTFILES_PLATFORM, skipping"
			continue
		fi

		# expand ~ to $HOME
		target="${target/#\~/$HOME}"

		local source="$DOTFILES_DIR/config/$name"

		if [[ ! -e "$source" ]]; then
			log_warn "configs: config/$name does not exist, skipping"
			continue
		fi

		# file-level config: if source is a dir and target basename exists inside,
		# symlink that specific file instead of the whole directory
		if [[ -d "$source" ]]; then
			local target_basename
			target_basename="$(basename "$target")"
			if [[ -e "$source/$target_basename" ]]; then
				source="$source/$target_basename"
			fi
		fi

		if [[ "$mode" == merge ]]; then
			if config_merge "$name" "$source" "$target"; then
				pending=$((pending + 1))
			fi
			continue
		fi

		if [[ -L "$target" ]]; then
			local current
			current="$(readlink -f "$target")"
			if [[ "$current" == "$(readlink -f "$source")" ]]; then
				log_verbose "configs: $name already linked"
				continue
			fi
		fi

		pending=$((pending + 1))

		if [[ -e "$target" && ! -L "$target" ]]; then
			local backup_dir
			backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d%H%M%S)"
			log_warn "configs: backing up $target → $backup_dir/"
			run_cmd mkdir -p "$backup_dir"
			run_cmd mv "$target" "$backup_dir/"
		fi

		log_info "configs: linking config/$name → $target"
		run_cmd mkdir -p "$(dirname "$target")"
		run_cmd ln -sfn "$source" "$target"
	done

	echo "$pending"
}

# config_merger FILE - prints the merge function for FILE's format, picked by
# extension; fails for formats merge doesn't support. Each merger takes
# TARGET SOURCE (TARGET may be /dev/null) and prints the merged file: a
# "managed by dotfiles" block with SOURCE's keys in its order and values,
# then a "not managed by dotfiles" block with TARGET's own keys in its order.
config_merger() {
	case "$1" in
	*.json) echo _config_merge_json ;;
	*.ini) echo _config_merge_ini ;;
	*) return 1 ;;
	esac
}

# rules in lib/merge-json.jq. Full-line // comments are dropped before
# parsing (VSCode-style JSONC); others make the merge fail.
_config_merge_json() {
	local target source="$2" filter="$DOTFILES_DIR/lib/merge-json.jq"
	target="$(sed '/^[[:space:]]*\/\//d' "$1")" || return 1

	local -A parts
	local part members
	for part in managed local; do
		members="$(jq -s --indent 4 --slurpfile repo "$source" --arg part "$part" \
			-f "$filter" <<<"$target")" || return 1
		# keep only the members: drop the object's own braces
		members="${members#\{}"
		members="${members%\}}"
		members="${members#$'\n'}"
		parts[$part]="${members%$'\n'}"
	done

	local out='{'
	if [[ -n "${parts[managed]}" ]]; then
		out+=$'\n    // managed by dotfiles\n'"${parts[managed]}"
	fi
	if [[ -n "${parts[local]}" ]]; then
		if [[ -n "${parts[managed]}" ]]; then
			out+=','
		fi
		out+=$'\n    // not managed by dotfiles\n'"${parts[local]}"
	fi
	printf '%s\n}\n' "$out"
}

# rules in lib/merge-ini.awk
_config_merge_ini() {
	awk -v repo="$2" -f "$DOTFILES_DIR/lib/merge-ini.awk" "$1" "$2"
}

# config_merge NAME SOURCE TARGET - merges the repo file SOURCE into TARGET
# (layout and format rules: config_merger). A missing TARGET, or a symlink
# left by link mode, starts from SOURCE alone.
# Returns 0 if TARGET changed (or would, in dry-run).
config_merge() {
	local name="$1" source="$2" target="$3"

	if [[ ! -f "$source" ]]; then
		log_warn "configs: $name merges a single file, but config/$name has no $(basename "$target")"
		return 1
	fi

	local merger
	if ! merger="$(config_merger "$target")"; then
		log_warn "configs: $name: merge doesn't support $(basename "$target") yet, skipping"
		return 1
	fi

	local current=/dev/null
	if [[ -f "$target" && ! -L "$target" ]]; then
		current="$target"
	fi

	local merged
	if ! merged="$("$merger" "$current" "$source")"; then
		log_warn "configs: $name: can't merge config/$name into $target, skipping"
		return 1
	fi
	if [[ "$current" == "$target" && "$merged" == "$(<"$target")" ]]; then
		log_verbose "configs: $name already merged"
		return 1
	fi

	log_info "configs: merging config/$name → $target"
	if [[ "$DRY_RUN" != true ]]; then
		mkdir -p "$(dirname "$target")"
		# never write through a link-mode symlink into the repo
		if [[ -L "$target" ]]; then
			rm "$target"
		fi
		printf '%s\n' "$merged" >"$target"
	fi
	return 0
}
