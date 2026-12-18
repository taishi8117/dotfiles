# Checking Orion

"Remote" checks can be run over SSH; "on the laptop" ones need a person at it.

## System (remote)

```sh
rpm-ostree status                 # booted deployment, layered packages
mokutil --sb-state                # SecureBoot enabled
getenforce                        # Enforcing
systemctl --failed                # only systemd-remount-fs (known, harmless)
journalctl -b | grep gkr-pam      # "...unlocked keyring"
```

## Desktop (remote)

```sh
export XDG_RUNTIME_DIR=/run/user/$(id -u)
export SWAYSOCK=$(ls $XDG_RUNTIME_DIR/sway-ipc.*.sock)
systemctl --user list-units --state=failed,activating 'orion-*' claude-inbox waybar   # none: all running
pgrep -a 'waybar$|swayidle|fcitx5|dunst'           # one of each
pgrep -af 'orion-sky --follow|shooting-stars'      # the desktop sky: one of each
pgrep swaynag || echo "config loaded cleanly"      # no Sway config errors
swaymsg -t get_outputs | jq '.[].scale'            # 1.6
fc-list | grep -c 'Ioskeley Mono Term'             # font installed
timeout 3 ~/.config/waybar/net | head -1          # {"text": "... wifi <name>", "tooltip": ...}
```

## On the laptop

| Check | Expect |
|---|---|
| Bar | workspaces left; ↓↑ rates, wifi name, cpu/mem/bat, world clock, time + Unix time; text centred |
| Focus | other windows dimmed, soft border on the focused one; none with a single window |
| Cmd+Space | launcher opens; Esc closes |
| Cmd+, → each entry | the right tool, floating and dark |
| Cmd+W / Cmd+B | Wi-Fi / Bluetooth lists; connect, disconnect |
| `notify-send hello world` | quiet card, bottom right |
| Click the clock, send again, click again | `dnd 1` in the bar, then the held one appears |
| Volume / brightness keys | one-line popup with a thin koke bar |
| Cmd+Ctrl+L, a wrong password, then the right one | star map; the middle belt star flickers, turns red, then unlocks |
| Lid closed and opened | suspends and resumes; lock screen on resume |
| Ctrl+Space in a terminal | Japanese input |
| Battery plugged / unplugged | `chg` / `bat` |
