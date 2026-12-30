#!/bin/bash
# Builds the Azure OS live/installer ISO. Run as root on Debian 13 (trixie), 64-bit PC.
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "Run with sudo"; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="${WORK:-/var/tmp/azureos-build}"

apt-get update
apt-get install -y live-build

mkdir -p "$WORK"; cd "$WORK"
lb clean --purge || true
rm -rf config auto

lb config \
  --distribution trixie \
  --architectures amd64 \
  --archive-areas "main contrib non-free-firmware" \
  --binary-images iso-hybrid \
  --debian-installer none \
  --iso-volume "AzureOS" \
  --iso-application "Azure OS" \
  --bootappend-live "boot=live components hostname=azureos username=azure user-fullname=Azure"

cat > config/package-lists/azure.list.chroot <<'LIST'
xorg
xfce4
xfce4-goodies
lightdm
lightdm-gtk-greeter
network-manager-gnome
pipewire-audio
pavucontrol
firefox-esr
libreoffice-writer
libreoffice-calc
vlc
gparted
sudo
x11-xserver-utils
calamares
calamares-settings-debian
firmware-linux
firmware-iwlwifi
firmware-realtek
firmware-atheros
LIST

INC=config/includes.chroot
mkdir -p $INC/usr/share/azureos $INC/usr/local/bin $INC/etc/xdg/autostart \
         $INC/etc/lightdm/lightdm-gtk-greeter.conf.d config/hooks/normal
cp "$HERE"/branding/*.png $INC/usr/share/azureos/

cat > $INC/etc/lightdm/lightdm-gtk-greeter.conf.d/50-azure.conf <<'CONF'
[greeter]
background=/usr/share/azureos/wallpaper.png
CONF

# Sets the wallpaper once, at each user's first login
cat > $INC/usr/local/bin/azure-first-login <<'SH'
#!/bin/sh
mark="$HOME/.config/azureos-done"
[ -e "$mark" ] && exit 0
sleep 3
for m in $(xrandr | awk '/ connected/{print $1}'); do
  p="/backdrop/screen0/monitor$m/workspace0"
  xfconf-query -c xfce4-desktop -p "$p/last-image" --create -t string -s /usr/share/azureos/wallpaper.png
  xfconf-query -c xfce4-desktop -p "$p/image-style" --create -t int -s 5
done
mkdir -p "$HOME/.config" && touch "$mark"
SH

cat > $INC/etc/xdg/autostart/azure-first-login.desktop <<'DESK'
[Desktop Entry]
Type=Application
Name=Azure OS setup
Exec=/usr/local/bin/azure-first-login
OnlyShowIn=XFCE;
DESK

cat > config/hooks/normal/0100-azure.hook.chroot <<'HOOK'
#!/bin/sh
set -e
chmod +x /usr/local/bin/azure-first-login
dpkg-divert --add --rename --divert /usr/lib/os-release.debian /usr/lib/os-release
cat > /usr/lib/os-release <<'OS'
PRETTY_NAME="Azure OS 1.0"
NAME="Azure OS"
ID=azureos
ID_LIKE=debian
VERSION_ID="1.0"
VERSION="1.0"
VERSION_CODENAME=trixie
OS
printf 'Azure OS 1.0 \\n \\l\n\n' > /etc/issue
# Name shown in the installer
f=/etc/calamares/branding/debian/branding.desc
if [ -f "$f" ]; then
  sed -i -E 's/^( *(productName|shortProductName|versionedName|shortVersionedName|bootloaderEntryName):).*/\1 "Azure OS"/' "$f"
fi
HOOK
chmod +x config/hooks/normal/0100-azure.hook.chroot

lb build
cp ./*.iso "$HERE/azure-os.iso"
echo "Done: $HERE/azure-os.iso"
