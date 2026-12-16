#!/usr/bin/env bash
# Apply this repo to a throwaway home as each machine type and check the result.
# Scripts (packages, systemd) and externals (git clones) are left out: no network, no sudo.
# Usage: tests/smoke.sh
# shellcheck disable=SC2016,SC2034 # check() evals its single-quoted test, so the vars it reads look unused
set -euo pipefail

SRC="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
fails=0
check() { if (eval "$2"); then printf 'ok   %s\n' "$1"; else printf 'FAIL %s\n' "$1"; fails=$((fails + 1)); fi; }

apply_as() { # apply_as <hosttype> [private true|false] -> sets D, PKG, PRIV, EXT
  D="$T/$1-${2:-false}"
  mkdir -p "$D"
  local cz=(chezmoi --source "$SRC" --destination "$D" --config "$D/.cz.toml" --persistent-state "$D/.cz.boltdb" --cache "$D/.cz-cache")
  "${cz[@]}" init --no-tty \
    --promptChoice "Machine type (desktop installs the gaming/creative extras)=$1" \
    --promptBool "Also apply private dotfiles from a private git repo (needs SSH access to it)=${2:-false}" \
    --promptString "Private dotfiles repo URL (ssh://...)=ssh://git@example.invalid/me/private.git" >/dev/null
  "${cz[@]}" apply --no-tty --exclude scripts,externals
  PKG="$("${cz[@]}" execute-template <"$SRC/run_onchange_before_10-packages.sh.tmpl")"
  PRIV="$("${cz[@]}" execute-template <"$SRC/run_after_20-private-dotfiles.sh.tmpl")"
  EXT="$("${cz[@]}" execute-template <"$SRC/.chezmoiexternal.toml.tmpl")"
}

# --- desktop -------------------------------------------------------------------
apply_as desktop
check "desktop: zshrc applied" '[ -f "$D/.zshrc" ]'
check "desktop: hyprland entry point" '[ -f "$D/.config/hypr/hyprland.lua" ]'
check "desktop: keeps its DP-2 layout" 'grep -q "DP-2" "$D/.config/hypr/monitors.lua"'
check "desktop: has the fallback monitor rule" 'grep -q "output = \"\"" "$D/.config/hypr/monitors.lua"'
# .chezmoi.homeDir is the real home even with --destination
check "desktop: MangoHud path comes from the template, not a literal" 'grep -qx "output_folder=$HOME" "$D/.config/MangoHud/MangoHud.conf" && grep -q "{{ .chezmoi.homeDir }}" "$SRC/dot_config/MangoHud/MangoHud.conf.tmpl"'
check "desktop: package script installs the desktop list" 'grep -qx "steam" <<<"$PKG"'
check "desktop: package script is valid bash" 'bash -n <<<"$PKG"'
check "desktop: keeps the Spanish e-ID stack" 'grep -qx "autofirma-bin" <<<"$PKG" && grep -qx "pcsc-tools" <<<"$PKG"'
check "desktop: waybar scripts are executable" '[ -x "$D/.config/waybar/scripts/fans.sh" ]'
check "private off: no private apply script" '[ -z "$(tr -d "[:space:]" <<<"$PRIV")" ]'
check "private off: no private external" '! grep -q "ssh://" <<<"$EXT"'
check "desktop: no laptop.lua" '[ ! -e "$D/.config/hypr/laptop.lua" ]'
check "desktop: hyprland does not require laptop" '! grep -q "require(\"./laptop\")" "$D/.config/hypr/hyprland.lua"'
check "desktop: no eDP-1 rule" '! grep -q "eDP-1" "$D/.config/hypr/monitors.lua"'
check "desktop: waybar has no battery" '! grep -q "\"battery\"" "$D/.config/waybar/config"'
check "desktop: waybar keeps its per-output workspaces" 'grep -q "\"DP-2\": \[1, 2, 3, 4, 5\]" "$D/.config/waybar/config"'
check "desktop: Super+L keeps swaylock" 'grep -q "swaylock --screenshots" "$D/.config/hypr/binds.lua"'
check "desktop: no laptop lock files" '[ ! -e "$D/.config/hypr/hyprlock" ] && [ ! -e "$D/.config/swayidle" ]'
check "desktop: hyprlock.conf has no fingerprint block" '! grep -q "fingerprint {" "$D/.config/hypr/hyprlock.conf"'
check "desktop: ghostty is the terminal, foot server kept" 'grep -q "Return.*ghostty" "$D/.config/hypr/binds.lua" && grep -q "foot --server" "$D/.config/hypr/startup.lua" && grep -qx "font-size = 12" "$D/.config/ghostty/config"'
check "desktop: waybar font size 12" 'grep -q "font-size: 12px" "$D/.config/waybar/style.css" && ! grep -q "font-size: 13px" "$D/.config/waybar/style.css"'
check "desktop: foot font size 12" 'grep -qx "font=FiraCode Nerd Font:style=Bold:size=12" "$D/.config/foot/foot.ini"'

# --- laptop --------------------------------------------------------------------
apply_as laptop
check "laptop: no desktop monitor layout" '! grep -q "DP-2" "$D/.config/hypr/monitors.lua"'
check "laptop: fallback monitor rule" 'grep -q "output = \"\"" "$D/.config/hypr/monitors.lua"'
check "laptop: no MangoHud" '[ ! -e "$D/.config/MangoHud" ]'
check "laptop: package script skips the desktop list" '! grep -qx "steam" <<<"$PKG" && grep -qx "brightnessctl" <<<"$PKG"'
check "laptop: package script still has the base list" 'grep -qx "hyprland" <<<"$PKG"'
check "laptop: no Spanish e-ID stack (desktop only)" '! grep -qx "autofirma-bin" <<<"$PKG"'
check "laptop: laptop.lua installed" '[ -f "$D/.config/hypr/laptop.lua" ]'
check "laptop: hyprland requires laptop" 'grep -qx "require(\"./laptop\")" "$D/.config/hypr/hyprland.lua"'
check "laptop: backlight keys are not bound twice" '[ "$(cat "$D"/.config/hypr/{binds,laptop}.lua | grep -c "XF86MonBrightnessUp")" -eq 1 ]'
check "laptop: built-in panel at scale 1.6" 'grep -qE "output = \"eDP-1\".*scale = 1\.6" "$D/.config/hypr/monitors.lua"'
check "laptop: waybar shows the battery" 'grep -q "\"battery\", \"clock\"" "$D/.config/waybar/config" && grep -q "\"battery\": {" "$D/.config/waybar/config"'
check "laptop: waybar workspaces on every output" 'grep -q "\"\*\": \[1, 2, 3, 4, 5\]" "$D/.config/waybar/config" && ! grep -q "\"DP-2\"" "$D/.config/waybar/config"'
check "laptop: waybar drops desktop-only sensors" '! grep -qE "\"temperature#(gpu|nvme2)\"," "$D/.config/waybar/config"'
check "laptop: Super+L runs hyprlock" 'grep -q "pidof hyprlock || hyprlock" "$D/.config/hypr/binds.lua" && ! grep -q swaylock "$D/.config/hypr/binds.lua"'
check "laptop: hyprlock unlocks with the fingerprint" 'awk "/fingerprint \\{/,/\\}/" "$D/.config/hypr/hyprlock.conf" | grep -q "enabled = true"'
check "laptop: hyprlock texts are in English" 'grep -q "Touch the sensor" "$D/.config/hypr/hyprlock.conf" && grep -q "LC_TIME=C" "$D/.config/hypr/hyprlock.conf"'
check "laptop: hyprlock widget scripts are executable" 'for f in battery music weather; do [ -x "$D/.config/hypr/hyprlock/$f.sh" ] || exit 1; done'
check "laptop: every hyprlock script it calls is shipped" 'for f in $(grep -oE "\\\$dir/[a-z]+\.sh" "$D/.config/hypr/hyprlock.conf" | sort -u | sed "s#\\\$dir/##"); do [ -x "$D/.config/hypr/hyprlock/$f" ] || { echo "missing $f"; exit 1; }; done'
check "laptop: weather never looks up the location by IP" '! grep -rqiE "ipinfo|ip-api|ifconfig.me" "$D/.config/hypr/hyprlock" && [ -z "$(HOME="$T/nohome" bash "$D/.config/hypr/hyprlock/weather.sh")" ]'
check "laptop: swayidle locks with hyprlock in the background" 'grep -q "hyprlock &" "$D/.config/swayidle/config" && ! grep -q swaylock "$D/.config/swayidle/config" && [ -x "$D/.config/swayidle/dpms.sh" ]'
check "laptop: polkit agent starts with Hyprland" 'grep -q "hyprpolkitagent" "$D/.config/hypr/laptop.lua"'
check "laptop: lock packages listed" 'grep -qx hyprlock <<<"$PKG" && grep -qx fprintd <<<"$PKG"'
check "laptop: ghostty is the terminal" 'grep -q "Return.*ghostty" "$D/.config/hypr/binds.lua" && ! grep -q "\"foot" "$D/.config/hypr/binds.lua" "$D/.config/hypr/startup.lua" "$D/.config/waybar/config" && grep -qx "font-size = 11" "$D/.config/ghostty/config"'
check "laptop: waybar font size 13" 'grep -q "font-size: 13px" "$D/.config/waybar/style.css"'
check "laptop: foot font size 11" 'grep -qx "font=FiraCode Nerd Font:style=Bold:size=11" "$D/.config/foot/foot.ini"'
check "waybar config is valid JSON on both machines" '
  for h in desktop laptop; do python3 -c "import json,re,sys; json.loads(re.sub(r\"(?m)^\\s*//.*$\",\"\",open(sys.argv[1]).read()))" "$T/$h-false/.config/waybar/config" || exit 1; done'

# --- private on: cloned and applied by the run_after script, never fatal -------
apply_as laptop true
check "private on: script clones the URL given at init" 'grep -q "example.invalid/me/private.git" <<<"$PRIV" && bash -n <<<"$PRIV"'
check "private on: apply uses its own state" 'grep -q -- "--persistent-state" <<<"$PRIV"'
check "private: not a chezmoi external (a failed clone would abort the whole apply)" '! grep -q "ssh://" "$SRC/.chezmoiexternal.toml.tmpl"'
check "private: repo URL is not written in this repo" '! grep -rqE "ssh://[^ \"]*@[^ \"]*:[0-9]+" --exclude-dir=.git --exclude=.git --exclude=smoke.sh "$SRC"'
check "private: prompt defaults to no" 'grep -q "needs SSH access to it)\" false" "$SRC/.chezmoi.toml.tmpl"'
# The rendered script must exit 0 when the forge is unreachable.
fake="$T/fakegit"; mkdir -p "$fake"; printf '#!/bin/sh\nexit 128\n' >"$fake/git"; chmod +x "$fake/git"
check "private: unreachable forge only warns" 'HOME="$T/nohome" PATH="$fake:$PATH" bash <<<"$PRIV" 2>/dev/null'

# --- what Hyprland starts exists ---------------------------------------------
apply_as desktop
check "startup: every \$HOME/.config script it runs is shipped" '
  for f in $(grep -oE "\\\$HOME/\.config/[^\" ]+" "$D/.config/hypr/startup.lua" | sed "s#\\\$HOME/##"); do
    [ -x "$D/$f" ] || { echo "missing $f"; exit 1; }; done'
check "wallpaper rotation skips subfolders like Old/" 'HOME="$T/wp" bash -c "mkdir -p ~/Pictures/Wallhaven/Old && touch ~/Pictures/Wallhaven/new.png ~/Pictures/Wallhaven/Old/old.png"
  mkdir -p "$T/wpbin"; printf "#!/bin/sh\necho \"\$2\" >>\"$T/wp.log\"\n" >"$T/wpbin/awww"; chmod +x "$T/wpbin/awww"
  for i in 1 2 3 4 5 6 7 8 9 10; do HOME="$T/wp" PATH="$T/wpbin:$PATH" bash "$D/.config/swww/swww-randomize.sh" once >/dev/null; done
  grep -q "new.png" "$T/wp.log" && ! grep -q "/Old" "$T/wp.log"'
check "startup: no bash script started through sh" '! grep -qE "exec_cmd\(\"sh \\\$HOME" "$D/.config/hypr/startup.lua"'
check "startup: bar falls back to waybar without vibebar" 'grep -q "exec waybar" "$D/.config/hypr/startup.lua"'
# Each program the configs launch must come from a package list (or be part of a listed package).
check "every launched program is in a package list" '
  declare -A pkg_of=([swayosd-server]=swayosd [swayosd-client]=swayosd [awww-daemon]=awww [hyprpm]=hyprland
    [gnome-keyring-daemon]=gnome-keyring [networkmanager_dmenu]=networkmanager-dmenu-git [swaylock]=swaylock-effects-git
    [streamcontroller]=streamcontroller-git [notify-send]=libnotify [checkupdates]=pacman-contrib)
  skip=" dbus-update-activation-environment systemctl sh grim swappy "
  lists="$(sed "s/#.*//" "$SRC"/packages/base.txt "$SRC"/packages/desktop.txt | awk NF)"
  for cmd in $(grep -ohE "exec_cmd\(\"[a-z_-]+|exec_cmd\(\[\[[a-z_-]+" "$D/.config/hypr/startup.lua" "$D/.config/hypr/binds.lua" | sed -E "s/exec_cmd\(\"?\[?\[?//" | sort -u) notify-send checkupdates yad playerctl; do
    case "$skip" in *" $cmd "*) continue ;; esac
    p="${pkg_of[$cmd]:-$cmd}"
    grep -qx "$p" <<<"$lists" || { echo "no package for $cmd ($p)"; exit 1; }
  done'

# --- own scripts create what they write to ------------------------------------
check "inode-guard creates its log folder" 'HOME="$T/ig" INODE_GUARD_LIMIT=101 bash "$D/.local/bin/inode-guard" && [ -s "$T/ig/.local/state/dev-clean/inode-guard.log" ]'
check "dev-clean creates its log folder before writing" 'grep -q "mkdir -p \"\$(dirname \"\$log\")\"" "$D/.local/bin/dev-clean"'
check "devfs counts open files as busy" 'grep -q "\"\$p\"/fd/\*" "$D/.local/bin/devfs"'
check "package script builds paru when pacman has none" 'grep -q "aur.archlinux.org/paru-bin.git" "$SRC/run_onchange_before_10-packages.sh.tmpl"'

# --- repo files never land in the home ------------------------------------------
check "README, packages and tests stay out of the home" '[ ! -e "$D/README.md" ] && [ ! -e "$D/packages" ] && [ ! -e "$D/tests" ]'

# --- this repo is public: nothing personal or secret ----------------------------
check "zshrc parses" 'zsh -n "$SRC/dot_zshrc"'
check "zshrc only points at ssh-agent when its socket exists" 'grep -q "\[\[ -S .*ssh-agent.socket\" \]\] && export SSH_AUTH_SOCK" "$SRC/dot_zshrc"'
check "gitleaks finds nothing" 'gitleaks dir "$SRC" --no-banner --redact >/dev/null 2>&1'
# Generic leaks. Words that would identify me (city, hosts, forge, ISP) live in a local
# denylist from the private dotfiles, so the list itself is never published.
personal='/home/[a-z]+/|\.lan\b|BEGIN [A-Z ]*PRIVATE KEY|api_key *=|(TOKEN|KEY|SECRET)="[A-Za-z0-9_-]{12,}'
check "no personal paths, hosts or inline keys" '! grep -rIEin "$personal" --exclude-dir=.git --exclude=.git --exclude=smoke.sh "$SRC"'
denylist="${DOTFILES_DENYLIST:-$HOME/.config/dotfiles/public-denylist.txt}"
if [ -s "$denylist" ]; then
  check "nothing from the private denylist" '! grep -rIin -f <(grep -v "^\s*#" "$denylist" | awk NF) --exclude-dir=.git --exclude=.git "$SRC"'
else
  printf 'skip private denylist (%s not found)\n' "$denylist"
fi

printf '\n%s\n' "$([ "$fails" -eq 0 ] && echo "all passed" || echo "$fails failed")"
[ "$fails" -eq 0 ]
