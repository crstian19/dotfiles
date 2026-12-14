# dotfiles

My Arch/CachyOS desktop and shell, managed with [chezmoi](https://www.chezmoi.io): Hyprland
(Lua config), waybar, foot/ghostty, zsh with starship and atuin, and the package lists to
rebuild a machine.

Coding-agent config (Claude Code, pi, Codex, skills) is not here: it lives in its own repo and
installs with its own `bootstrap`.

## New machine

```sh
sudo pacman -S --needed chezmoi git
chezmoi init --apply crstian19/dotfiles
```

`init` asks two things, once:

- **Machine type**: `desktop` or `laptop`. It picks the package list, the monitor layout and the
  desktop-only files.
- **Private dotfiles** (default no): whether to also apply the private half (git identity, SSH
  hosts, local settings) from a private repo, and its SSH URL. The URL stays in the local chezmoi
  config, never in this repo. If the clone fails it only warns; the public files are already in
  place.

Then `apply` installs `packages/base.txt` plus the machine's list with `paru` (it asks for sudo;
skip with `DOTFILES_SKIP_PACKAGES=1`; on plain Arch it builds `paru` from the AUR first), writes the files, enables the user timers and, if asked,
clones and applies the private half.

## Layout

| Path | What |
|---|---|
| `dot_zshrc` | zsh; every tool is optional, so a machine without one just skips its block |
| `dot_config/hypr/` | Hyprland 0.57 Lua config; `monitors.lua.tmpl` keeps the desktop's layout, others get a catch-all rule |
| `dot_config/waybar/` | fallback bar, styles and the scripts it calls. The usual bar is vibebar (own project, built from `crstian19/vibebar` into `~/.local/bin`); Hyprland starts waybar when vibebar is not there |
| `dot_config/swww/` | wallpaper rotation (`awww`), started by Hyprland |
| `dot_config/{foot,ghostty,cava,MangoHud,starship.toml,atuin}` | terminals and tools |
| `dot_config/systemd/user/` + `dot_local/bin/` | `dev-clean` (weekly cache cleanup) and `inode-guard` (root inode warning) timers, plus `devfs` and `hass-call` |
| `packages/base.txt` | every machine |
| `packages/desktop.txt`, `packages/laptop.txt` | per machine type |
| `.chezmoi.toml.tmpl` | the two `init` questions |
| `.chezmoiexternal.toml.tmpl` | zsh-wakatime |
| `run_onchange_before_10-packages.sh.tmpl` | installs the lists; runs again when a list changes |
| `run_after_20-private-dotfiles.sh.tmpl` | clones or updates the private half and applies it with a second chezmoi instance; never fails the apply |
| `run_onchange_after_30-systemd-user.sh.tmpl` | enables the timers |

## Machine differences

One `main` branch for every machine; no per-machine branches or full per-machine copies. Put each
difference in the smallest place that fits:

| How much differs | Where |
|---|---|
| A few lines | `{{ if eq .hosttype "laptop" }}` in a `.tmpl` file (see `dot_config/hypr/monitors.lua.tmpl`) |
| A whole file | `hosts/<hosttype>/<file>` (ignored by chezmoi) pulled in by a `.tmpl` with `{{ include (printf "hosts/%s/input.lua" .hosttype) }}` |
| Only on one machine type | a `{{ if ne .hosttype "..." }}` block in `.chezmoiignore` |
| Packages | `packages/<hosttype>.txt` |
| One machine only, not worth the repo | `~/.config/zsh/local.zsh` and similar local files |

## Private half

chezmoi wants one source of truth; this repo stays the main one and is public, so anything
personal goes to a second, private source applied after it (the approach from the chezmoi FAQ).
It has its own config and state; `chezmoi-private` (a function in `~/.zshrc`) runs chezmoi on it:

```sh
chezmoi-private add ~/.ssh/config
chezmoi-private cd     # commit and push from there
```

Secrets go in neither repo: tokens live in Infisical or in local files the configs read at
runtime (`~/.config/waybar/secrets.env`, `~/.config/claude/grafana.env`). Non-secret local
settings, such as the weather city or the VPN exit node, go in `~/.config/waybar/local.env`
(shipped by the private half); without it the weather scripts locate by IP.

## Day to day

```sh
chezmoi edit ~/.config/hypr/binds.lua   # or edit in place, then: chezmoi re-add <file>
chezmoi diff && chezmoi apply
chezmoi update                          # pull + apply on another machine
```

`nwg-displays` rewrites `~/.config/hypr/monitors.lua`; copy the new layout into the desktop
branch of `monitors.lua.tmpl` by hand (a template cannot be `re-add`ed).

## Tests

```sh
tests/smoke.sh   # applies to a throwaway home as desktop and laptop; checks for secrets and personal data
```

The personal-data check also reads `~/.config/dotfiles/public-denylist.txt` when present
(words that must never be published, shipped by the private half).
