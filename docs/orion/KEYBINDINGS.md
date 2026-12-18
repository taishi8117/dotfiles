# Orion keys

`Cmd` is the Windows-logo key (Sway's `$mod`). Sources:
`sway/config.d/50-keybindings.conf` and Fedora's `/etc/sway/config`.

## Open things

| Keys | Does |
|---|---|
| Cmd+Enter | terminal (Alacritty) |
| Cmd+Shift+Enter | Chrome, senri.io profile (other profiles: Cmd+O) |
| Cmd+Alt+N | ChatGPT in Chrome, in the senri.io profile |
| Cmd+O | Chrome profile picker: a new window in the chosen profile, or incognito (last row) |
| Cmd+E | files (Thunar) |
| Cmd+A | "awake" on/off: no automatic lock or screen-off (click "awake" in the bar to turn it off) |
| Cmd+D | dim other windows on/off (kept across restarts) |
| Cmd+V | Tailscale exit node (or click `vpn` in the bar) |
| Cmd+Shift+A | sound output / input: the one in use is marked; picking one moves what's playing to it; "volumes per app…" opens the mixer |
| Cmd+I | Claude Code agents here and on dev-horus-03, waiting ones first; Enter goes to that agent's tmux window, in the terminal already showing its session if there is one. A notification comes when one finishes or waits on you: click it, or Enter on it in Cmd+Shift+N |
| Cmd+S | Slack: bring it out of the scratchpad (or start it); again puts it back |
| Cmd+M | Slack's quick switcher (Ctrl+K) from anywhere: channels, DMs, people, unreads first |
| Cmd+Space | web search (Google, in the senri.io Chrome profile); `map …` (Google Maps, in the aya.yale.edu profile), `def …`, `en …` / `jp …` (English / Japanese pages only), `d …` (DuckDuckGo), end with `!` for suggestions |
| Alt+Space | launcher (apps); press again or Esc to close |
| Cmd+Shift+Space | run a command |
| Cmd+P / Cmd+Shift+P | 1Password quick access / 1Password |
| Cmd+, | settings: wifi, bluetooth, network, sound, display, power (profiles, battery limit) |
| Cmd+W | Wi-Fi list |
| Cmd+B | Bookmarks of the senri.io Chrome profile, recently used first; Enter opens one there |
| Ctrl+Shift+V (terminal) | Paste. Text as usual; an image or copied files become paths in the prompt (uploaded first when the terminal is on dev-horus-03), so Claude Code attaches them |
| Cmd+Shift+B | Bluetooth list |
| Cmd+N | notifications on/off (do not disturb) |
| Cmd+Shift+N | recent notifications; pick one to open it, or clear the history |
| Cmd+Esc / Cmd+Shift+Esc | dismiss the newest / all notifications |
| Cmd+Shift+S | screenshot with drawing (swappy): drag an area, annotate, Ctrl+C copy / Ctrl+S save |
| Print / Alt+Print / Ctrl+Print | screenshot of screen / window / area |
| Cmd+Ctrl+L | lock |

## Windows and workspaces

| Keys | Does |
|---|---|
| Cmd+H/J/K/L or arrows | focus left/down/up/right |
| Cmd+Shift+H/J/K/L or arrows | move window |
| Cmd+Q (or Cmd+Shift+Q) | close window |
| Cmd+F | fullscreen |
| Cmd+Shift+F | float / tile |
| Cmd+G | next window opens beside (Cmd+Backspace toggles beside / below) |
| Cmd+Backspace | toggle split direction |
| Cmd+T | tmux sessions: attach, or start a new one |
| tmux prefix, then u | copy a URL from the pane to the clipboard, whole even when it wraps (with several, pick from a menu); paste it in Chrome |
| Cmd+Shift+T | tabbed layout on/off |
| Cmd+R | resize mode (H/J/K/L or arrows, Esc to leave) |
| Cmd+Ctrl+M / Cmd+Ctrl+A | to scratchpad / show the next one or hide it (Slack is Cmd+S, never here) |
| Cmd+1…0 | go to workspace |
| Cmd+Shift+1…0 | send window to workspace |
| Cmd+Alt+1…0 | take window to workspace |
| Cmd+Tab / Cmd+Shift+Tab | next / previous workspace |
| Cmd+Ctrl+Shift+H / L | move workspace to the left / right screen |
| Cmd+Shift+C | reload Sway's config |
| Cmd+Shift+E | exit Sway |

## Typing

| Keys | Does |
|---|---|
| Caps Lock | Ctrl |
| Ctrl+Space | Japanese input (Mozc) on/off |
| Ctrl+Shift+Space (Alacritty) | vi mode |
| Shift+Enter (Alacritty) | newline without sending |

## Bar and touchpad

- Click the clock: this month's calendar; scroll on it: the month before or after. Right-click: show the last notification again.
- World clocks: hover for every city's time and daylight; scroll to travel an hour earlier (up) or later (down) and see all cities then; click, or wait 30 s, to come back to now.
- Cmd+W: Wi-Fi list (hover the network segment for its card). Click cpu, mem or the battery: power profiles.
- Tap to click; click with two fingers for right-click; scrolling follows your
  fingers.

## Desktop sky

- Orion on the desktop leans as the real one does where you are: on its side
  as it rises, upright at its highest, the other way as it sets.
- About every 5 minutes a shooting star crosses it; more often around the real
  meteor showers, flying out of their radiants (the Orionids from beside
  Betelgeuse in October, the Geminids from above Castor in December). About one
  in 50 is a fireball.
- About every 4 minutes one of the bright stars glints: it slowly swells and
  fades back, tinted toward its real colour (Betelgeuse orange, Rigel blue-white).
- Tune or turn off in `~/.config/shooting-stars.conf` (`every = 300`,
  `count = 1`, `showers = on`, `fireballs = on`, `glints = 240`).
- Try it on an empty workspace: `~/.config/sway/shooting-stars now 20`,
  `… fireball`, `… glint`, or `… shower orionids` (also quadrantids, lyrids, eta-aquariids,
  perseids, leonids, geminids, ursids).
