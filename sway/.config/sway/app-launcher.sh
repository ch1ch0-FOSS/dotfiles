#!/bin/sh
# Beads Task: iac-q4bg.11 (desktop-only application launcher - ch1ch0 profile)
# Created: 2026-12-24
# Status: deployed via ~/dotfiles (symlinked into ~/.config/sway)
# Source of truth: ~/dotfiles/sway/.config/sway/app-launcher.sh
# Provenance: logic-identical port of the validated starcraft wrapper
#   (~/iac roles/t480-starcraft-session/files/app-launcher.sh). Keep both
#   copies in sync; the only difference is this header.
# Owner decision 2026-12-24: adopt the tty3 desktop-only launcher on tty2 -
# `wmenu-run` lists and runs $PATH programs (shell commands), which the
# owner excluded for the gaming profile and now for the admin GUI too.
# Review Points:
#   - [ ] TODO: Owner test of Mod+d on tty2 after the sway reload.
#
# Safety model (identical to the starcraft wrapper):
#   - Lists ONLY XDG desktop entries (Type=Application; skips Hidden, NoDisplay,
#     Terminal=true, and entries whose TryExec binary is absent).
#   - The wmenu selection must EXACTLY match a listed entry; free-form input
#     (e.g. wmenu's Shift+Return) is rejected without executing anything.
#   - Launching is delegated to `gio launch <desktop file>`; Exec= lines are
#     never parsed, evaluated, or executed by this script (no eval, no sh -c).
#
# Known limitations (documented, by design):
#   - Terminal=true entries are skipped (no terminal launch context configured).
#   - Only the plain Name= value is shown (localized Name[xx] keys ignored).
#   - Duplicate desktop-file IDs: first match in XDG data-dir precedence wins.
#   - Duplicate display names across different IDs: alphabetically first wins.
#   - /bin/sh is bash on Fedora (uses `read -d ''`).
#   - Fuzzel fallback (if this wrapper proves unsafe/awkward): fuzzel app mode
#     with list-executables-in-path=no and execute-input disabled.

set -eu
umask 077

PROMPT=${STARCRAFT_APPS_PROMPT:-Apps}
MENU_LINES=${STARCRAFT_APPS_MENU_LINES:-20}

command -v wmenu >/dev/null 2>&1 || exit 1
command -v gio   >/dev/null 2>&1 || exit 1

tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/starcraft-launcher.XXXXXX") || exit 1
trap 'rm -rf "$tmp_dir"' EXIT HUP INT TERM
list_file="$tmp_dir/files.list"
map_file="$tmp_dir/map.tsv"

# 1) Collect .desktop files in XDG precedence order (XDG_DATA_HOME, then $XDG_DATA_DIRS).
data_home=${XDG_DATA_HOME:-$HOME/.local/share}
data_dirs=${XDG_DATA_DIRS:-/usr/local/share:/usr/share}
old_ifs=$IFS
IFS=:
for data_dir in "$data_home" $data_dirs; do
    IFS=$old_ifs
    [ -n "$data_dir" ] || continue
    apps_dir="$data_dir/applications"
    [ -d "$apps_dir" ] || continue
    find "$apps_dir" -maxdepth 3 \( -type f -o -type l \) -name '*.desktop' -print0 |
        while IFS= read -r -d '' desktop_file; do
            printf '%s\0%s\0' "$apps_dir" "$desktop_file"
        done >>"$list_file"
done
IFS=$old_ifs

[ -s "$list_file" ] || exit 0

# 2) Build the display-name -> desktop-file map (TAB separated).
seen_ids="|"
while IFS= read -r -d '' apps_dir && IFS= read -r -d '' desktop_file; do
    [ -e "$desktop_file" ] || continue

    # Keep the map parseable: skip paths containing TAB or newline.
    case "$desktop_file" in
        *"$(printf '\t')"*) continue ;;
        *"
"*) continue ;;
    esac

    # Parse fields from the [Desktop Entry] header group only.
    fields=$(awk -F= '
        /^\[/ { inhdr = ($0 == "[Desktop Entry]") ? 1 : 0; next }
        inhdr && $1 ~ /^(Type|Name|Hidden|NoDisplay|Terminal|TryExec)$/ {
            print $1 "=" substr($0, index($0, "=") + 1)
        }' "$desktop_file")

    entry_type=""
    entry_name=""
    entry_hidden=""
    entry_nodisplay=""
    entry_terminal=""
    entry_tryexec=""
    while IFS= read -r field; do
        [ -n "$field" ] || continue
        key=${field%%=*}
        val=${field#*=}
        case "$key" in
            Type)      entry_type=$val ;;
            Name)      if [ -z "$entry_name" ]; then entry_name=$val; fi ;;
            Hidden)    entry_hidden=$val ;;
            NoDisplay) entry_nodisplay=$val ;;
            Terminal)  entry_terminal=$val ;;
            TryExec)   entry_tryexec=$val ;;
        esac
    done <<EOF
$fields
EOF

    if [ "$entry_type" != "Application" ] || [ -z "$entry_name" ]; then
        continue
    fi
    if [ "$entry_hidden" = "true" ] || [ "$entry_nodisplay" = "true" ] ||
       [ "$entry_terminal" = "true" ]; then
        continue
    fi

    # Names must be single-line and TAB-free to keep the map parseable.
    case "$entry_name" in
        *"$(printf '\t')"*) continue ;;
        *"
"*) continue ;;
    esac

    # Honor TryExec: skip entries whose program is not installed.
    if [ -n "$entry_tryexec" ]; then
        case "$entry_tryexec" in
            /*) if [ ! -x "$entry_tryexec" ]; then continue; fi ;;
            *)  if ! command -v -- "$entry_tryexec" >/dev/null 2>&1; then continue; fi ;;
        esac
    fi

    # XDG spec: duplicate desktop-file IDs - first in precedence order wins.
    entry_id=${desktop_file#"$apps_dir"/}
    case "$seen_ids" in
        *"|$entry_id|"*) continue ;;
    esac
    seen_ids="$seen_ids$entry_id|"

    printf '%s\t%s\n' "$entry_name" "$desktop_file" >>"$map_file"
done <"$list_file"

[ -s "$map_file" ] || exit 0

# 3) Sort the map by display name (deterministic menu order).
TAB=$(printf '\t')
LC_ALL=C sort -t "$TAB" -k1,1 "$map_file" >"$tmp_dir/map.sorted"

# 4) Menu. Escape exits non-zero -> treat as "cancel" (exit 0).
selection=$(cut -f1 "$tmp_dir/map.sorted" | wmenu -i -l "$MENU_LINES" -p "$PROMPT") || exit 0
[ -n "$selection" ] || exit 0

# 5) Fail-closed lookup: only an exact, known entry can launch.
target=$(awk -F'\t' -v sel="$selection" '$1 == sel { print $2; exit }' "$tmp_dir/map.sorted")
case "$target" in
    */applications/*) : ;;
    *) exit 1 ;;
esac
[ -f "$target" ] || exit 1

# 6) Launch via GIO (performs Desktop Entry Exec expansion itself).
trap - EXIT HUP INT TERM
rm -rf "$tmp_dir"
exec gio launch "$target"
