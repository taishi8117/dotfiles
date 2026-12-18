# Orion: setting up from scratch

Orion is a ThinkPad X1 Carbon Gen 13 (2880×1800 OLED, 14") running **Fedora 45
Sway Atomic**. The root filesystem is read-only; system packages are layered with
`rpm-ostree` and need a reboot. Everything in your home directory comes from this
repository.

Secure Boot, SELinux (enforcing), full-disk encryption and the firewall stay on.
Nothing here needs passwordless sudo.

## 1. System packages

Run on the laptop (Fedora only lets the person at the keyboard change packages),
then reboot:

```sh
rpm-ostree install \
  1password 1password-cli alacritty fcitx5 fcitx5-mozc fd-find fzf git \
  gnome-keyring gnome-keyring-pam google-chrome-stable google-noto-sans-cjk-fonts \
  mosh neovim python3-neovim ripgrep tailscale tmux zsh \
  NetworkManager-tui wdisplays mate-polkit swappy wtype
systemctl reboot
```

1Password, Chrome and Tailscale come from their vendors' repositories, which
must be added under `/etc/yum.repos.d/` first. `gnome-keyring-pam` unlocks the
login keyring with your login password. NetworkManager-tui is only a fallback;
day to day, Wi-Fi is in the launcher.

## 2. Dotfiles

```sh
git clone <this repository> ~/dotfiles && cd ~/dotfiles
git submodule update --init

make zsh_install        # zsh, its plugins (no zplug), git aliases
make vim_install        # Neovim and plugins
make tmux_install       # tmux config + plugins
make alacritty_install  # terminal config
make fonts_install      # Ioskeley Mono Term (pinned release, checksum-verified)
make sway_install       # Sway drop-ins, bar, notifications, launcher, lock
                        # screen, input method, wallpaper and lock images
chsh -s /usr/bin/zsh
```

Then log out and back in. (`swaymsg reload` plus `exec zsh` in open shells picks up
most changes, but not the session services below, which start at login.)

## 3. What `make sway_install` links

| File in this repo | Installed as |
|---|---|
| `sway/config.d/40-look.conf` | `~/.config/sway/config.d/` — colours, borders, gaps, scale, wallpaper, GTK dark mode and fonts |
| `sway/config.d/50-keybindings.conf` | `~/.config/sway/config.d/` — keys, touchpad, Caps as Ctrl, fcitx5 |
| `sway/sway-dim` | `~/.config/sway/` — dims every window but the focused one |
| `sway/settings` | `~/.config/sway/` — settings, Wi-Fi, Bluetooth and power menus |
| `waybar/` | `~/.config/waybar` — the bar and its scripts |
| `dunst/dunstrc` | `~/.config/dunst/` — notifications |
| `rofi/config.rasi` | `~/.config/rofi/` — launcher |
| `swaylock/config` | `~/.config/swaylock/` — lock screen |
| `sway/environment.d/60-input-method.conf` | `~/.config/environment.d/` |
| `sway/fcitx5-profile` | copied once to `~/.config/fcitx5/profile` (fcitx5 rewrites it) |
| `sway/fcitx5-waylandim.conf` | `~/.config/fcitx5/conf/waylandim.conf` — one virtual keyboard (Chromium apps such as Spotify crashed at start without it) |
| `wallpaper/orion-sky` | `~/.config/sway/` — run with `--follow` (a service) to keep the desktop leaning with the real Orion |
| `sway/shooting-stars` | `~/.config/sway/` — shooting stars, meteor showers, fireballs and star glints over the desktop |
| `sway/swayidle` | `~/.config/sway/` — automatic lock and screen-off (a service) |
| `sway/systemd/*.service` | `~/.config/systemd/user/`, enabled — the session's long-running programs (with Fedora's own `waybar.service`, also enabled) |
| `sway/systemd/orion-restart.conf` | `~/.config/systemd/user/{orion-,claude-inbox,waybar}.service.d/restart.conf` — each comes back 5 s after it ends, stops at logout |
| `sway/config.d/90-bar.conf`, `90-swayidle.conf`, `95-autostart-policykit-agent.conf` | `~/.config/sway/config.d/` — empty on purpose: they replace Fedora's files that would start a second bar, swayidle or agent |

If one of those programs crashes it is back within 5 s, and a bar script within
5 s too (waybar's `restart-interval`). Check them with
`systemctl --user status 'orion-*' waybar`; restart one by hand with
`systemctl --user restart waybar` (sway reload no longer restarts the bar). If
the lock service isn't running, the bar shows "no auto-lock" in red.

`wallpaper/orion-sky` draws `~/.local/share/backgrounds/orion-{desktop,lock}.png`;
the desktop is redrawn as Orion's real tilt changes; the lock image is fixed,
centred on Alnilam.
Shooting stars read `~/.config/shooting-stars.conf` if it exists (`every`,
`count`, `showers`, `fireballs`, `glints`; see the top of `sway/shooting-stars`).
Everything else comes from Fedora's own Sway configuration, which these files
layer over rather than replace.

## 4. Things you do by hand

- Sign in to 1Password; in its settings turn on the Chrome integration and
  "unlock using system authentication". Leave the SSH agent off until it is
  set up deliberately (Milestone 2).
- Sign in to Chrome; install the 1Password extension.
- Fingerprint, for sudo and system prompts (1Password unlock) and the lock
  screen (below); login stays on password (it also unlocks the keyring). Enrol with
  `fprintd-enroll`, keep a `sudo -i` shell open as a way back, then add one line
  above the first `auth include system-auth` in `/etc/pam.d/sudo` and in
  `/etc/pam.d/polkit-1` (a copy of `/usr/lib/pam.d/polkit-1`; it won't follow
  Fedora's version if that changes):
  `auth       sufficient   pam_fprintd.so max-tries=2 timeout=10`.
  Over SSH, sudo skips the reader and asks for the password.
  Undo: delete that line from `/etc/pam.d/sudo` and remove `/etc/pam.d/polkit-1`.
- Lock screen fingerprint: replace `/etc/pam.d/swaylock` (Fedora's original is in
  `/usr/etc/pam.d/swaylock`) with: `pam_unix.so nodelay` as
  `[success=done default=ignore]`, then `pam_fprintd.so max-tries=2 timeout=10` as
  `sufficient`, then `pam_deny.so` as `required`. A typed password is checked at
  once; Enter on an empty field waits for a finger.
- Lid closed (at the monitor): sudo, admin prompts and the lock screen skip the
  fingerprint and ask for the password at once. With a `sudo -i` shell open:
  `sudo sh ~/dotfiles/system/install-lid-fingerprint.sh` (adds a lid check,
  system/lid-closed, above each fingerprint line; undo is in the script).
- Apps: `flatpak --user install flathub io.mpv.Mpv io.github.seadve.Kooha org.libreoffice.LibreOffice`
  (LibreOffice: its own entries make it the app for Word, Excel and PowerPoint files)
  (Flathub's mpv plays H.264/HEVC, which Fedora's ffmpeg-free leaves out);
  `rpm-ostree install zathura zathura-pdf-mupdf fuzzel` (PDFs, colours in zathura/zathurarc; fuzzel for the Super+Space search, sharp and
  with Japanese input, which rofi offers only one of).
- System rules: battery charge limit (75-80 %, liftable once from the power
  menu) and Bluetooth wake (keyboard or mouse wakes Orion; with the lid closed
  it stays awake only with a monitor attached):
  `sudo sh ~/dotfiles/system/install-rules.sh`.
- Password prompts: `rpm-ostree install mate-polkit`; the dotfiles start MATE's
  agent instead of LXQt's (`sway/systemd/orion-polkit-agent.service`).
- Tailscale: `sudo tailscale up` (and `--ssh` only while provisioning remotely).
- Slack, the desktop app from Flathub (no reboot, sandboxed; `flatpak update`
  updates it):
  ```sh
  flatpak --user remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  flatpak --user install flathub com.slack.Slack
  ```

## The look, in one place

Palette (Senri night, koke accent): ground `#0E0D0B`, windows `#1C1A17`,
cream `#EFECE1`, text `#CFC9BA`, stone `#9A9284`, hairline `#2E2A25`,
soft border `#5F5950`, koke `#8FA07A`, akane `#D27C70` (the only alarm colour).
Font: Ioskeley Mono Term, 10 pt (bar 13 px). Screen scale 1.6.
The terminal's 16 colours stay gruvbox to match Neovim (gruvbox-material).
