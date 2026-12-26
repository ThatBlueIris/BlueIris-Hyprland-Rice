#!/usr/bin/env bash
# Installs the login theme. Run it with sudo once, and again only if the theme itself changes.
set -euo pipefail
here=$(dirname "$(readlink -f "$0")")
dst=/usr/share/sddm/themes/pixel-city
rm -rf "$dst"
cp -r --no-preserve=ownership "$here/pixel-city" "$dst"
chmod -R u=rwX,go=rX "$dst"
# The one file `rice` may write: which scene to show
scene=$(sed -n 's/^LOGIN="\([a-z-]*\)".*/\1/p' "$here/../$(cat "$here/../.current")/rice.conf")
printf '[General]\nscene=%s\n' "$scene" > "$dst/theme.conf.user"
chown "$SUDO_USER" "$dst/theme.conf.user"
sed -i 's/^Current=.*/Current=pixel-city/' /etc/sddm.conf.d/theme.conf
echo "Login theme installed, showing $scene. Log out to see it."
