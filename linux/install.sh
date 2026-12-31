#!/usr/bin/env bash
#
# Set up the Arch / EndeavourOS laptop (ASUS G531GD) after chezmoi.
#
#   sudo pacman -S --needed chezmoi git
#   chezmoi init --apply https://github.com/Bento688/dotfiles.git
#   bash ~/.local/share/chezmoi/linux/install.sh
#
# Safe to re-run. Update the system first: sudo pacman -Syu
set -euo pipefail
cd "$(dirname "$0")"

PACKAGES=(
  hyprland xdg-desktop-portal-hyprland xdg-desktop-portal-gtk noctalia ghostty keyd
  noctalia-greeter plymouth
  ttf-ibmplex-mono-nerd adw-gtk-theme papirus-icon-theme capitaine-cursors
  grim wl-clipboard jq qt6-wayland qt5-wayland playerctl
  zsh zsh-autosuggestions zsh-syntax-highlighting zoxide fzf bat ripgrep fd lazygit
  neovim tmux tree-sitter-cli imagemagick base-devel unzip wget python-pip nodejs npm go
  lua-language-server bash-language-server pyright typescript-language-server gopls
  marksman yaml-language-server clang stylua prettier
)

# Apps to hide in the launcher. They stay installed.
HIDDEN_APPS=(
  arandr eos-apps-info eos-log-tool eos-quickstart welcome reflector-simple qv4l2 qvidcap
  rofi rofi-theme-selector stoken-gui stoken-gui-small thunar-bulk-rename thunar-settings
  thunar-volman-settings uxterm xterm xfce4-terminal yad-icon-browser yad-settings vim
)

sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"

# System files
sudo install -Dm644 etc/keyd/laptop.conf /etc/keyd/laptop.conf
sudo install -Dm644 etc/udev/rules.d/61-gpu-names.rules /etc/udev/rules.d/61-gpu-names.rules
sudo install -Dm755 -t /usr/local/bin usr/local/bin/cmd-mode usr/local/bin/start-hyprland-when-active
sudo install -Dm644 -t /usr/local/share/wayland-sessions usr/local/share/wayland-sessions/hyprland-laptop.desktop

# Hyprland may run cmd-mode, and nothing else, without a password
rule=$(mktemp)
cat > "$rule" <<RULE
Defaults!/usr/local/bin/cmd-mode !syslog, !pam_session
$USER ALL=(root) NOPASSWD: /usr/local/bin/cmd-mode normal, /usr/local/bin/cmd-mode terminal
RULE
sudo visudo -cf "$rule"
sudo install -m440 "$rule" /etc/sudoers.d/cmd-mode
rm -f "$rule"

# Show only the fixed Hyprland session on the login screen (plus the X11 ones)
if [ -f /etc/lightdm/lightdm.conf ]; then
  sudo sed -i \
    -e 's|^#\?sessions-directory=.*|sessions-directory=/usr/share/xsessions:/usr/local/share/wayland-sessions|' \
    -e 's|^#\?user-session=.*|user-session=hyprland-laptop|' /etc/lightdm/lightdm.conf
fi

# Login page: noctalia-greeter on greetd. LightDM stays installed as a fallback:
#   sudo systemctl disable greetd && sudo systemctl enable lightdm
state=/var/lib/noctalia-greeter
sudo install -Dm644 etc/greetd/config.toml /etc/greetd/config.toml
sed "s/USERNAME/$USER/" var/lib/noctalia-greeter/greeter.toml |
  sudo install -Dm644 -o greeter -g greeter /dev/stdin "$state/greeter.toml"
# Noctalia can change sync.toml and the wallpaper (Settings > Security > Sync Now)
sudo test -e "$state/sync.toml" ||
  sudo install -m644 -o greeter -g greeter var/lib/noctalia-greeter/sync.toml "$state/sync.toml"
wallpaper="$HOME/Pictures/Wallpapers/airplane-track-dark-119015-3840x2160.jpg"
if [ -f "$wallpaper" ] && ! sudo test -e "$state/wallpaper.jpg"; then
  sudo install -m644 -o greeter -g greeter "$wallpaper" "$state/wallpaper.jpg"
fi
# This session needs uwsm, which is not installed. Hide it on the login page.
uwsm_session=usr/share/wayland-sessions/hyprland-uwsm.desktop
if ! pacman-conf NoExtract | grep -qx "$uwsm_session"; then
  sudo sed -i "s|^#\?NoExtract *=.*|&\nNoExtract   = $uwsm_session|" /etc/pacman.conf
fi
sudo rm -f "/$uwsm_session"
sudo systemctl disable lightdm 2>/dev/null || true
sudo systemctl enable greetd

# Startup picture. Fallback boot entries keep the old options, with text.
theme=usr/share/plymouth/themes/everforest
sudo install -Dm644 -t "/$theme" "$theme"/*
sudo install -m644 -t "/$theme" /usr/share/plymouth/themes/spinner/{bullet,entry,lock,capslock,keyboard,keymap-render}.png
sudo install -Dm644 etc/plymouth/plymouthd.conf /etc/plymouth/plymouthd.conf
if ! grep -qw splash /etc/kernel/cmdline; then
  sudo cp /etc/kernel/cmdline /etc/kernel/cmdline_fb
  echo "$(cat /etc/kernel/cmdline) quiet splash loglevel=3 rd.udev.log_level=3" | sudo tee /etc/kernel/cmdline >/dev/null
  sudo reinstall-kernels
fi
# Hold Space during startup to open the boot menu
sudo sed -i 's/^timeout .*/timeout menu-hidden/' /efi/loader/loader.conf

sudo udevadm control --reload
sudo systemctl enable --now keyd
sudo keyd reload

# Launcher
apps="$HOME/.local/share/applications"
mkdir -p "$apps"
for app in "${HIDDEN_APPS[@]}"; do
  src="/usr/share/applications/$app.desktop"
  if [ -f "$src" ] && [ ! -e "$apps/$app.desktop" ]; then
    sed '0,/^\[Desktop Entry\]/s//[Desktop Entry]\nNoDisplay=true/' "$src" > "$apps/$app.desktop"
  fi
done

# Shell and tmux
[ -d "$HOME/.oh-my-zsh" ] || git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
tpm="$HOME/.config/tmux/plugins/tpm"
[ -d "$tpm" ] || git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpm"
"$tpm/bin/install_plugins"
go install github.com/joshmedeski/sesh/v2@latest
[ "$(getent passwd "$USER" | cut -d: -f7)" = /usr/bin/zsh ] || sudo usermod -s /usr/bin/zsh "$USER"

echo "Done. Restart the laptop. In Neovim, run :Lazy restore and :TSInstallAll once."
