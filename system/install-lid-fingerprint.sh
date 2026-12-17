#!/bin/sh
# With the lid closed, skip the fingerprint step of sudo, admin dialogs and the
# lock screen and go straight to the password. Run with sudo, keeping a spare
# `sudo -i` shell open. Safe to run again. If the check can't run, the
# fingerprint step runs as before.
# Undo: for each file below, mv <file>.before-lid <file>.
set -eu
here=$(dirname "$(readlink -f "$0")")
install -D -m 0755 "$here/lid-closed" /usr/local/libexec/lid-closed
restorecon /usr/local/libexec/lid-closed
line='auth       [success=1 default=ignore]   pam_exec.so quiet /usr/local/libexec/lid-closed'
for f in /etc/pam.d/sudo /etc/pam.d/polkit-1 /etc/pam.d/swaylock; do
  if ! grep -q pam_fprintd.so "$f"; then echo "$f: no fingerprint step, left alone"; continue; fi
  if grep -q lid-closed "$f"; then echo "$f: already done"; continue; fi
  cp -p "$f" "$f.before-lid"
  sed -i "/pam_fprintd.so/i $line" "$f"
  restorecon "$f"
  echo "$f: added (previous version in $f.before-lid)"
done
