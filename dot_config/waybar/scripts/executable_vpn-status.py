#!/usr/bin/env python3
"""VPN egress status for Waybar: NetBird and Cloudflare WARP.

Answers one question at a glance: am I leaving through my own ISP, or through
somewhere else? That distinction is the whole point — being *on* the NetBird mesh
still sends your traffic out through your ISP, which is no help at all when an
address is null-routed. Only an exit node changes where you come out.

  vpn-status.py            print the JSON Waybar expects
  vpn-status.py --toggle   turn the exit node on or off

Costs ~60 ms: 'netbird status --json' is 80 ms worst case, 'routes list' 10 ms,
warp-cli 3 ms. At interval 10 that is background noise.
"""
import html
import json
import os
import re
import subprocess
import sys

def local_env(name, default=""):
    """Read a setting from ~/.config/waybar/local.env (KEY=value lines), then the environment."""
    path = os.path.expanduser("~/.config/waybar/local.env")
    if os.path.exists(path):
        for line in open(path):
            key, _, value = line.strip().partition("=")
            if key == name:
                return value.strip().strip('"')
    return os.environ.get(name, default)


# Name of the NetBird route to toggle; set in local.env (kept out of the public repo).
EXIT_NODE = local_env("NB_EXIT_NODE")
TIMEOUT = 6
SIGNAL = 9  # must match "signal" of custom/vpn in the waybar config

# Font Awesome 6 — that is what the bar loads, not a Nerd Font.
ICON_WARP = ""      # cloud
ICON_SHIELD = ""    # shield-halved: on the mesh, still leaving via your ISP
ICON_GLOBE = ""     # globe-americas: leaving through the exit node

ON = "<span color='#a6e3a1'></span>"    # green check
OFF = "<span color='#f38ba8'></span>"   # red xmark
UNKNOWN = "<span color='#f9e2af'></span>"  # amber question mark


def run(*cmd):
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=TIMEOUT)
        return r.stdout if r.returncode == 0 else ""
    except Exception:
        return ""


def warp_state():
    # "connected" is a substring of "disconnected" — match the whole word or the
    # module reports a tunnel that isn't there.
    out = run("warp-cli", "--accept-tos", "status").lower()
    if not out:
        return None
    return re.search(r"\bconnected\b", out) is not None


def netbird_state():
    raw = run("netbird", "status", "--json")
    # up is tri-state on purpose: True, False, or None for "could not ask".
    # Reporting a healthy tunnel as Disconnected because a 6s timeout expired is
    # worse than admitting we don't know — it sends you chasing a problem that
    # isn't there.
    state = {"up": None, "exit_node": None, "fqdn": "", "peers": None, "ip": ""}
    if raw:
        try:
            d = json.loads(raw)
            state["up"] = (d.get("daemonStatus") == "Connected"
                           and bool((d.get("management") or {}).get("connected")))
            state["fqdn"] = d.get("fqdn", "")
            state["ip"] = (d.get("netbirdIp") or "").split("/")[0]
            p = d.get("peers") or {}
            if "connected" in p and "total" in p:
                state["peers"] = (p["connected"], p["total"])
        except ValueError:
            pass

    # The JSON reports networks: null even with an exit node selected, so the real
    # route state has to be asked for separately.
    current = None
    for line in run("netbird", "routes", "list").splitlines():
        line = line.strip()
        if line.startswith("- ID:"):
            current = line.split("ID:", 1)[1].strip()
        elif line.lower().startswith("status:") and "not selected" not in line.lower():
            if "selected" in line.lower():
                state["exit_node"] = current
    return state


def marker(state):
    return ON if state is True else (OFF if state is False else UNKNOWN)


def row(label, on, value, note):
    """One line of the tooltip: marker, name, state, and what it means.

    The marker is pre-rendered markup, so it must not go through html.escape.
    """
    mark = marker(on)
    return (f"{mark} <b>{html.escape(label)}</b>  "
            f"<span size='smaller'>{html.escape(value)}</span>\n"
            f"   <span size='smaller' alpha='60%'>{html.escape(note)}</span>")


def main():
    if "--toggle" in sys.argv:
        # Waybar forks on-click without waiting and re-runs exec right away, so the
        # icon used to show the *old* state for up to 10s; a second click then
        # undid the first and the exit node "came back by itself". Toggle
        # synchronously and then poke the module via its signal so it redraws now.
        if not EXIT_NODE:
            return  # no exit node configured on this machine
        listing = run("netbird", "routes", "list")
        if "- ID:" not in listing:
            # Could not read the routes: never select blindly on an unknown state.
            return
        st = netbird_state()
        subprocess.run(
            ["netbird", "routes", "deselect" if st["exit_node"] else "select", EXIT_NODE],
            capture_output=True, timeout=TIMEOUT)
        subprocess.run(["pkill", f"-RTMIN+{SIGNAL}", "-x", "waybar"])
        return

    warp = warp_state()
    nb = netbird_state()
    leaving_elsewhere = bool(nb["exit_node"]) or warp is True

    icons, classes = [], []
    if nb["exit_node"]:
        icons.append(ICON_GLOBE)
        classes.append("exit")
    elif nb["up"] is True:
        icons.append(ICON_SHIELD)
        classes.append("netbird")
    if warp:
        icons.append(ICON_WARP)
        classes.append("warp")

    peers = f"{nb['peers'][0]}/{nb['peers'][1]} peers" if nb["peers"] else "no peer data"

    lines = [
        "<b>Network egress</b>",
        f"<span size='smaller' alpha='70%'>Leaving through "
        f"{'a tunnel' if leaving_elsewhere else 'your own ISP'}</span>",
        "",
        row("NetBird mesh", nb["up"],
            {True: "Connected", False: "Disconnected"}.get(nb["up"], "Status unavailable"),
            f"Private WireGuard mesh · {peers}"),
        row("Exit node", bool(nb["exit_node"]) if nb["up"] is not None else None,
            nb["exit_node"] or "Not selected",
            "Routes all traffic out through the remote peer"),
        row("Cloudflare WARP", warp,
            {True: "Connected", False: "Disconnected"}.get(warp, "Not installed"),
            "Bypasses ISP blocks, but many services reject its IPs"),
        "",
    ]
    if nb["fqdn"]:
        lines.append(f"<span size='smaller' alpha='60%'>{html.escape(nb['fqdn'])}"
                     + (f" · {html.escape(nb['ip'])}" if nb["ip"] else "") + "</span>")
    lines.append("<span size='smaller' alpha='60%'>Click to toggle the exit node</span>")

    print(json.dumps({
        "text": " ".join(icons),
        "tooltip": "\n".join(lines),
        "class": "-".join(classes) if classes else "off",
    }, ensure_ascii=False))


if __name__ == "__main__":
    main()
