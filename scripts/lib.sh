#!/usr/bin/env bash
# =============================================================================
# My Brain Is Full - Crew :: Shared library
# Sourced by launchme.sh and updateme.sh — do NOT execute directly.
# =============================================================================

# ── Colors ────────────────────────────────────────────────────────────────────
if [[ -t 1 ]]; then
  GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
  RED='\033[0;31m'; BOLD='\033[1m'; DIM='\033[2m'; NC='\033[0m'
else
  GREEN=''; CYAN=''; YELLOW=''; RED=''; BOLD=''; DIM=''; NC=''
fi

# ── Logging ───────────────────────────────────────────────────────────────────
# Everything is on stderr to keep stdout clean for machine-readable output in updateme.sh.
info()    { echo -e "   ${CYAN}>${NC} $*" >&2; }
success() { echo -e "   ${GREEN}✓${NC} $*" >&2; }
warn()    { echo -e "   ${YELLOW}!${NC} $*" >&2; }
die()     { echo -e "\n   ${RED}Error: $*${NC}\n" >&2; exit 1; }

# ── Path resolution ───────────────────────────────────────────────────────────
# Sets SCRIPT_DIR, REPO_DIR, VAULT_DIR globals.
# Usage: resolve_paths "${BASH_SOURCE[0]}"
resolve_paths() {
  SCRIPT_DIR="$(cd "$(dirname "$1")" && pwd)"
  REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
  VAULT_DIR="$(cd "$REPO_DIR/.." && pwd)"
  [[ -d "$REPO_DIR/agents"     ]] || die "Can't find agents/ in $REPO_DIR — are you running this from the repo?"
  [[ -d "$REPO_DIR/references" ]] || die "Can't find references/ in $REPO_DIR"
}

# ── Change tracking ───────────────────────────────────────────────────────────
# Set by copy_if_changed and merge_marked_file after every call.
_LAST_CHANGED=0

# Controls per-file logging in install_* functions.
# Set VERBOSE_COPY=1 in the caller for per-file change output (used by updateme.sh).
VERBOSE_COPY=0

# ── copy_if_changed <src> <dst> ───────────────────────────────────────────────
# Copies src to dst only when they differ or dst doesn't exist.
# Sets _LAST_CHANGED=1 if a copy was made, 0 otherwise.
copy_if_changed() {
  local src="$1" dst="$2"
  _LAST_CHANGED=0
  if ! diff -q "$src" "$dst" >/dev/null 2>&1; then
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    _LAST_CHANGED=1
  fi
}

# ── copy_tree_if_changed <src_dir> <dst_dir> ────────────────────────────────
# Overlays a source directory tree onto the destination when files differ or
# the destination does not exist. This preserves nested skill assets/scripts
# needed by platforms such as Codex CLI.
copy_tree_if_changed() {
  local src="$1" dst="$2"
  _LAST_CHANGED=0
  if [[ ! -d "$dst" ]] || ! diff -qr "$src" "$dst" >/dev/null 2>&1; then
    mkdir -p "$dst"
    cp -R "$src/." "$dst/"
    _LAST_CHANGED=1
  fi
}

# ── _insert_after_start_marker <dst> <content> ───────────────────────────────
# Inserts <content> immediately after the MBIFC:CUSTOM_AGENTS_START line in dst.
# dst must already exist and contain the marker.
_insert_after_start_marker() {
  local dst="$1" content="$2"
  [[ -z "$content" ]] && return 0

  local start_line
  start_line=$(grep -n '<!-- MBIFC:CUSTOM_AGENTS_START -->' "$dst" | head -1 | cut -d: -f1)
  [[ -z "$start_line" ]] && return 0

  local saved_file tmpfile
  saved_file="$(mktemp)"
  tmpfile="$(mktemp)"
  # printf '%s\n' ensures a trailing newline so the next file line starts cleanly.
  # bash $() strips trailing newlines, so content never has one already.
  printf '%s\n' "$content" > "$saved_file"

  {
    head -n "$start_line" "$dst"
    cat "$saved_file"
    tail -n +"$((start_line + 1))" "$dst"
  } > "$tmpfile"

  mv "$tmpfile" "$dst"
  rm -f "$saved_file"
}

# ── merge_marked_file <src> <dst> ─────────────────────────────────────────────
# Copies src to dst, preserving content between <!-- MBIFC:CUSTOM_AGENTS_START -->
# and <!-- MBIFC:CUSTOM_AGENTS_END --> markers from the existing dst.
#
# Handles three cases:
#   1. dst doesn't exist              → plain copy
#   2. Both src and dst have markers  → marker-based merge (primary path)
#   3. src has markers, dst doesn't   → migration: extracts legacy custom rows
#                                       from pre-marker installations
#
# Sets _LAST_CHANGED=1 if dst was written.
merge_marked_file() {
  local src="$1" dst="$2"
  _LAST_CHANGED=0

  # Case 1: dst doesn't exist yet
  if [[ ! -f "$dst" ]]; then
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    _LAST_CHANGED=1
    return 0
  fi

  local src_has_markers=0 dst_has_markers=0
  grep -q '<!-- MBIFC:CUSTOM_AGENTS_START -->' "$src" 2>/dev/null && src_has_markers=1
  grep -q '<!-- MBIFC:CUSTOM_AGENTS_START -->' "$dst" 2>/dev/null && dst_has_markers=1

  # src has no markers → standard copy-if-changed
  if [[ $src_has_markers -eq 0 ]]; then
    copy_if_changed "$src" "$dst"
    return 0
  fi

  # Case 3: src has markers, dst doesn't → migration from old format
  if [[ $dst_has_markers -eq 0 ]]; then
    local custom_rows=""
    local CORE_NAMES="architect scribe sorter seeker librarian postman"
    while IFS= read -r row; do
      local aname
      aname=$(printf '%s' "$row" | awk -F'|' '{gsub(/^[[:space:]]+|[[:space:]]+$/, "", $2); print $2}')
      if [[ -n "$aname" ]] && ! echo " $CORE_NAMES " | grep -qw " $aname "; then
        custom_rows="${custom_rows}${row}"$'\n'
      fi
    done < <(grep "^|" "$dst" 2>/dev/null \
               | grep -v "^|[[:space:]]*Name[[:space:]]*|" \
               | grep -v "^|[-:[:space:]]*|")

    cp "$src" "$dst"
    _LAST_CHANGED=1

    if [[ -n "$custom_rows" ]]; then
      _insert_after_start_marker "$dst" "$custom_rows"
      warn "Migrated legacy custom agents in $(basename "$dst") to MBIFC marker format"
    fi
    return 0
  fi

  # Case 2: both have markers → extract saved content, build merged result,
  # only update dst if the result actually differs (ensures idempotency).
  local saved_content
  saved_content=$(awk \
    '/<!-- MBIFC:CUSTOM_AGENTS_START -->/{f=1; next}
     /<!-- MBIFC:CUSTOM_AGENTS_END -->/{f=0}
     f{print}' \
    "$dst")

  local merged; merged="$(mktemp)"
  cp "$src" "$merged"
  [[ -n "$saved_content" ]] && _insert_after_start_marker "$merged" "$saved_content"

  if ! diff -q "$merged" "$dst" >/dev/null 2>&1; then
    cp "$merged" "$dst"
    _LAST_CHANGED=1
    [[ $VERBOSE_COPY -eq 1 && -n "$saved_content" ]] && info "Merged: $(basename "$src") (custom content preserved)"
  fi
  rm -f "$merged"
}

# ── Manifest helpers ──────────────────────────────────────────────────────────
# Single unified manifest at $VAULT_DIR/.{framework}/.mbifc-manifest
# Format: INI-style with [section] headers, one entry per line.
#
# PLATFORM_VAULT_DIR must be set before calling these functions (e.g.
# $VAULT_DIR/.claude for claude-code, $VAULT_DIR/.opencode for opencode).
# Defaults to $VAULT_DIR/.claude for backwards compatibility.

manifest_read() {
  local section="$1"
  local file="${PLATFORM_VAULT_DIR:-$VAULT_DIR/.claude}/.mbifc-manifest"
  [[ -f "$file" ]] || return 0
  awk -v sec="[$section]" '
    $0 == sec         { found=1; next }
    found && /^\[[a-zA-Z0-9_-]+\]$/ { exit }
    found && NF > 0   { print }
  ' "$file"
}

manifest_write() {
  local section="$1"; shift
  local entries=("$@")
  local file="${PLATFORM_VAULT_DIR:-$VAULT_DIR/.claude}/.mbifc-manifest"
  mkdir -p "$(dirname "$file")"
  local tmpfile; tmpfile="$(mktemp)"
  local in_section=0 section_written=0

  if [[ -f "$file" ]]; then
    while IFS= read -r line || [[ -n "$line" ]]; do
      if [[ "$line" == "[$section]" ]]; then
        in_section=1; continue
      fi
      if [[ "$line" =~ ^\[[a-zA-Z0-9_-]+\]$ ]] && [[ $in_section -eq 1 ]]; then
        in_section=0
        # Write the replacement section, then the next section header
        { printf '[%s]\n' "$section"
          for e in "${entries[@]}"; do [[ -n "$e" ]] && printf '%s\n' "$e"; done
          printf '\n'
        } >> "$tmpfile"
        section_written=1
      fi
      [[ $in_section -eq 0 ]] && printf '%s\n' "$line" >> "$tmpfile"
    done < "$file"
  fi

  # Section wasn't encountered, or was at end of file with no following section
  if [[ $section_written -eq 0 ]]; then
    { printf '[%s]\n' "$section"
      for e in "${entries[@]}"; do [[ -n "$e" ]] && printf '%s\n' "$e"; done
      printf '\n'
    } >> "$tmpfile"
  fi

  mv "$tmpfile" "$file"
}

manifest_remove() {
  local section="$1" name="$2"
  local file="${PLATFORM_VAULT_DIR:-$VAULT_DIR/.claude}/.mbifc-manifest"
  [[ -f "$file" ]] || return 0
  local tmpfile; tmpfile="$(mktemp)"
  local in_section=0
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" == "[$section]" ]]; then in_section=1; printf '%s\n' "$line" >> "$tmpfile"; continue; fi
    if [[ "$line" =~ ^\[[a-zA-Z0-9_-]+\]$ ]]; then in_section=0; fi
    if [[ $in_section -eq 1 && "$line" == "$name" ]]; then continue; fi
    printf '%s\n' "$line" >> "$tmpfile"
  done < "$file"
  mv "$tmpfile" "$file"
}

# Converts legacy per-directory .core-manifest files to the unified format.
# Runs only when legacy files are present; idempotent thereafter.
manifest_migrate() {
  local _fw_dir="${PLATFORM_VAULT_DIR:-$VAULT_DIR/.claude}"
  local agents_mf="$_fw_dir/agents/.core-manifest"
  local refs_mf="$_fw_dir/references/.core-manifest"
  [[ -f "$agents_mf" ]] || [[ -f "$refs_mf" ]] || return 0

  warn "Migrating legacy manifests to unified .mbifc-manifest..."

  if [[ -f "$agents_mf" ]]; then
    local entries=()
    while IFS= read -r line || [[ -n "$line" ]]; do [[ -n "$line" ]] && entries+=("$line"); done < "$agents_mf"
    manifest_write "agents" "${entries[@]}"
    rm "$agents_mf"
  fi

  if [[ -f "$refs_mf" ]]; then
    local entries=()
    while IFS= read -r line || [[ -n "$line" ]]; do [[ -n "$line" ]] && entries+=("$line"); done < "$refs_mf"
    manifest_write "references" "${entries[@]}"
    rm "$refs_mf"
  fi

  success "Manifest migrated to $(basename "$_fw_dir")/.mbifc-manifest"
}

# ── Deprecation ───────────────────────────────────────────────────────────────

# deprecate_removed <section> <src_dir> <dst_dir>
# Moves files listed in the manifest for <section> that no longer exist in
# <src_dir> to $PLATFORM_VAULT_DIR/deprecated/, prepending a DEPRECATED header.
# Prints the count of deprecated files to stdout.
deprecate_removed() {
  local section="$1" src_dir="$2" dst_dir="$3"
  local count=0

  while IFS= read -r name; do
    [[ -z "$name" ]] && continue
    [[ -f "$src_dir/$name" ]] && continue        # still in repo — keep it
    local vault_file="$dst_dir/$name"
    [[ -f "$vault_file" ]] || continue            # not present — skip
    [[ "$name" == *"-DEPRECATED"* ]] && continue  # already deprecated

    local dep_name="${name%.md}-DEPRECATED.md"
    local dep_dir="${PLATFORM_VAULT_DIR:-$VAULT_DIR/.claude}/deprecated"
    mkdir -p "$dep_dir"
    [[ -f "$dep_dir/$dep_name" ]] && continue     # already done in a prior run

    mv "$vault_file" "$dep_dir/$dep_name"
    { printf '########\nDEPRECATED DO NOT USE\n########\n\n'
      cat "$dep_dir/$dep_name"
    } > "$dep_dir/$dep_name.tmp"
    mv "$dep_dir/$dep_name.tmp" "$dep_dir/$dep_name"

    manifest_remove "$section" "$name"
    warn "Deprecated: $name → $(basename "${PLATFORM_VAULT_DIR:-$VAULT_DIR/.claude}")/deprecated/$dep_name"
    count=$((count + 1))
  done < <(manifest_read "$section")

  printf '%d' "$count"
}

# ── Component installers ──────────────────────────────────────────────────────
# Each function installs one component type and prints the changed-file count
# to stdout. All respect VERBOSE_COPY for per-file logging.
#
# USER_MUTABLE_REFS: space-separated list of reference filenames that may
# contain user-added content between MBIFC markers. These use merge_marked_file
# instead of copy_if_changed.
USER_MUTABLE_REFS="agents-registry.md"

install_agents() {
  local src_dir="$1" dst_dir="$2"
  local count=0 manifest=()
  mkdir -p "$dst_dir"
  for src in "$src_dir/"*; do
    [[ -f "$src" ]] || continue
    case "$src" in
      *.md|*.toml) ;;
      *) continue ;;
    esac
    local name; name="$(basename "$src")"
    manifest+=("$name")
    copy_if_changed "$src" "$dst_dir/$name"
    if [[ $_LAST_CHANGED -eq 1 ]]; then
      [[ $VERBOSE_COPY -eq 1 ]] && info "Updated agent: $name" || true
      count=$((count + 1))
    fi
  done
  manifest_write "agents" "${manifest[@]}"
  printf '%d' "$count"
}

# install_toml_agents <src_dir> <dst_dir>
# Copies *.toml agent files from src to dst. Used by Codex CLI platform installs
# where agents are .toml rather than .md. Tracked in the manifest under "agents".
install_toml_agents() {
  local src_dir="$1" dst_dir="$2"
  local count=0 manifest=()
  mkdir -p "$dst_dir"
  for src in "$src_dir/"*.toml; do
    [[ -f "$src" ]] || continue
    local name; name="$(basename "$src")"
    manifest+=("$name")
    copy_if_changed "$src" "$dst_dir/$name"
    if [[ $_LAST_CHANGED -eq 1 ]]; then
      [[ $VERBOSE_COPY -eq 1 ]] && info "Updated agent: $name" || true
      count=$((count + 1))
    fi
  done
  manifest_write "agents" "${manifest[@]}"
  printf '%d' "$count"
}

install_refs() {
  local src_dir="$1" dst_dir="$2"
  local count=0 manifest=()
  mkdir -p "$dst_dir"
  for src in "$src_dir/"*.md; do
    [[ -f "$src" ]] || continue
    local name; name="$(basename "$src")"
    local dst="$dst_dir/$name"
    manifest+=("$name")
    if [[ " $USER_MUTABLE_REFS " == *" $name "* ]]; then
      merge_marked_file "$src" "$dst"
    else
      copy_if_changed "$src" "$dst"
    fi
    if [[ $_LAST_CHANGED -eq 1 ]]; then
      [[ $VERBOSE_COPY -eq 1 ]] && info "Updated reference: $name" || true
      count=$((count + 1))
    fi
  done
  manifest_write "references" "${manifest[@]}"
  printf '%d' "$count"
}

install_skills() {
  local src_dir="$1" dst_dir="$2"
  local count=0 manifest=()
  [[ -d "$src_dir" ]] || { printf '0'; return 0; }
  for skill_src in "$src_dir/"*/; do
    [[ -f "${skill_src}SKILL.md" ]] || continue
    local name; name="$(basename "$skill_src")"
    manifest+=("$name")
    copy_tree_if_changed "$skill_src" "$dst_dir/$name"
    if [[ $_LAST_CHANGED -eq 1 ]]; then
      [[ $VERBOSE_COPY -eq 1 ]] && info "Updated skill: $name" || true
      count=$((count + 1))
    fi
  done
  manifest_write "skills" "${manifest[@]}"
  printf '%d' "$count"
}

install_hooks() {
  local src_dir="$1" dst_dir="$2"
  local count=0 manifest=()
  [[ -d "$src_dir" ]] || { printf '0'; return 0; }
  mkdir -p "$dst_dir"
  for src in "$src_dir/"*.sh; do
    [[ -f "$src" ]] || continue
    local name; name="$(basename "$src")"
    local dst="$dst_dir/$name"
    manifest+=("$name")
    copy_if_changed "$src" "$dst"
    if [[ $_LAST_CHANGED -eq 1 ]]; then
      chmod +x "$dst"
      [[ $VERBOSE_COPY -eq 1 ]] && info "Updated hook: $name" || true
      count=$((count + 1))
    fi
  done
  manifest_write "hooks" "${manifest[@]}"
  printf '%d' "$count"
}

# install_plugins <src_dir> <dst_dir>
# Copies *.js plugin files from src to dst. Mirrors install_hooks but for
# opencode plugins (the opencode framework expects JavaScript files under
# .opencode/plugins/). Tracked in the manifest under key "plugins".
install_plugins() {
  local src_dir="$1" dst_dir="$2"
  local count=0 manifest=()
  [[ -d "$src_dir" ]] || { printf '0'; return 0; }
  mkdir -p "$dst_dir"
  for src in "$src_dir/"*.js; do
    [[ -f "$src" ]] || continue
    local name; name="$(basename "$src")"
    local dst="$dst_dir/$name"
    manifest+=("$name")
    copy_if_changed "$src" "$dst"
    if [[ $_LAST_CHANGED -eq 1 ]]; then
      [[ $VERBOSE_COPY -eq 1 ]] && info "Updated plugin: $name" || true
      count=$((count + 1))
    fi
  done
  manifest_write "plugins" "${manifest[@]}"
  printf '%d' "$count"
}

# install_settings <src_json> <dst_dir>
# Always syncs settings.json from src to dst when they differ.
# Creates a .bak of the previous version so users can recover custom entries.
# Sets _LAST_CHANGED.
install_settings() {
  local src="$1" dst_dir="$2"
  local dst="$dst_dir/settings.json"
  _LAST_CHANGED=0
  [[ -f "$src" ]] || return 0
  mkdir -p "$dst_dir"
  if [[ ! -f "$dst" ]]; then
    cp "$src" "$dst"
    _LAST_CHANGED=1
  elif ! diff -q "$src" "$dst" >/dev/null 2>&1; then
    cp "$dst" "${dst}.bak"
    cp "$src" "$dst"
    _LAST_CHANGED=1
    [[ $VERBOSE_COPY -eq 1 ]] && info "Updated settings.json (previous version saved as settings.json.bak)" || true
    [[ $VERBOSE_COPY -eq 1 ]] && info "For custom hooks, use settings.local.json instead" || true
  fi
}

# install_dispatcher <src_file> <dst_path>
# Installs the generated dispatcher (CLAUDE.md) without clobbering hand edits.
# The checksum of the last installed copy is kept in the manifest
# ([dispatcher] section). If the vault copy still matches it (or does not
# exist), it is replaced. If it was edited by hand, it is left alone and the
# new version is written to <platform dir>/CLAUDE.md.new for the user to merge.
# Nothing is ever written next to the dispatcher in the vault root.
# Sets _LAST_CHANGED.
install_dispatcher() {
  local src="$1" dst="$2"
  _LAST_CHANGED=0
  [[ -f "$src" ]] || return 0
  local fw_dir="${PLATFORM_VAULT_DIR:-$VAULT_DIR/.claude}"
  local new_sum; new_sum="$(cksum < "$src" | awk '{print $1}')"

  if [[ -f "$dst" ]] && ! diff -q "$src" "$dst" >/dev/null 2>&1; then
    local cur_sum last_sum
    cur_sum="$(cksum < "$dst" | awk '{print $1}')"
    last_sum="$(manifest_read dispatcher | head -1)"
    if [[ "$cur_sum" != "$last_sum" ]]; then
      mkdir -p "$fw_dir"
      cp "$src" "$fw_dir/$(basename "$dst").new"
      warn "$(basename "$dst") has local edits; left as is. New version: $(basename "$fw_dir")/$(basename "$dst").new (merge it, or replace the file and re-run)."
      return 0
    fi
  fi

  copy_if_changed "$src" "$dst"
  manifest_write "dispatcher" "$new_sum"
  rm -f "$fw_dir/$(basename "$dst").new"
  [[ $_LAST_CHANGED -eq 1 && $VERBOSE_COPY -eq 1 ]] && info "Updated $(basename "$dst")" || true
}

# install_vault_owned <src> <dst>
# Copies a vault-level file (Meta/protocol.md, AGENTS.md) only when it does not
# exist yet. After that it belongs to the vault and updates never touch it.
install_vault_owned() {
  local src="$1" dst="$2"
  [[ -f "$src" && ! -f "$dst" ]] || return 0
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
}

# deprecate_removed_skills <src_dir> <dst_dir>
# Skills listed in the manifest that are no longer in the build are moved to
# <platform dir>/deprecated/skills/<name>, where the platform does not load them.
# Prints the count to stdout.
deprecate_removed_skills() {
  local src_dir="$1" dst_dir="$2" count=0
  local dep_dir="${PLATFORM_VAULT_DIR:-$VAULT_DIR/.claude}/deprecated/skills"
  while IFS= read -r name; do
    [[ -z "$name" ]] && continue
    [[ -d "$src_dir/$name" ]] && continue
    [[ -d "$dst_dir/$name" ]] || continue
    mkdir -p "$dep_dir"
    [[ -e "$dep_dir/$name" ]] && mv "$dep_dir/$name" "$dep_dir/$name.$(date +%Y%m%d%H%M%S)"
    mv "$dst_dir/$name" "$dep_dir/$name"
    manifest_remove "skills" "$name"
    warn "Deprecated skill: $name -> $(basename "${PLATFORM_VAULT_DIR:-$VAULT_DIR/.claude}")/deprecated/skills/$name"
    count=$((count + 1))
  done < <(manifest_read "skills")
  printf '%d' "$count"
}

# ── UI helpers ────────────────────────────────────────────────────────────────

print_banner() {
  local title="$1"
  echo ""
  echo -e "${BOLD}╔══════════════════════════════════════════╗${NC}"
  echo -e "${BOLD}║  My Brain Is Full - Crew :: ${title}${NC}"
  echo -e "${BOLD}╚══════════════════════════════════════════╝${NC}"
  echo ""
}
