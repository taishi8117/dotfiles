# From Charon to Orion

Charon (Ubuntu 22.04, Regolith 3 / i3, X11) stays as it is. Orion gets the same
habits on Sway (Wayland). This is what carried over, what changed, and what
deliberately did not move.

## Carried over

- zsh, Neovim, tmux and Alacritty configs from this repository. zsh no longer
  uses zplug: plugins are cloned by `make zsh_install` and loaded directly.
- Regolith/i3 key habits (see KEYBINDINGS.md), Caps Lock as Ctrl.
- Japanese input: fcitx5 + Mozc instead of ibus, Ctrl+Space to toggle.
- The bar's contents: network rates, Wi-Fi, VPN, cpu, memory, battery, world
  clock (sfo nyc utc ber tyo) and local time with the Unix timestamp. The
  VPN slot shows the Tailscale exit node rather than NordVPN.
- Neovim's look (gruvbox-material with the jellybeans status line) unchanged.

## Changed

| Charon | Orion |
|---|---|
| i3 + i3xrocks bar | Sway + Waybar |
| yellow on olive | Senri night with a koke accent; focus shown by a soft border and dimming |
| SauceCodePro | Ioskeley Mono Term |
| scale 1.5 (27" 4K monitor) | scale 1.6 (14" panel), about the same apparent size |
| ibus | fcitx5 + Mozc |
| Regolith's launcher | rofi, plus settings / Wi-Fi / Bluetooth / power lists |
| dunst (Regolith's) | dunst, quiet card; do-not-disturb from the bar |
| swaylock default | star map of Orion, the belt's middle star is the indicator |

## Not moved, on purpose

- No home directory copy, shell history, browser profiles, credentials or
  private keys. Orion gets its own keys (Milestone 2, through 1Password).
- No passwordless sudo.
- NordVPN: not installed (yours to decide whether it's needed).

## Still to do

- Milestone 2: SSH keys in 1Password, ProxyJump, secrets, dev environment.
- Milestone 4: battery charge limit, firmware updates, turning Tailscale SSH
  off after provisioning, backups, optional fingerprint unlock.
- After this branch merges: `make zsh_install` on the servers that pull it
  (zplug is gone; until then a new shell names the missing plugins). Charon
  stays on its own branch.
