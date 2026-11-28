#!/bin/bash
set -e

echo "[1/5] Criando Swapfile de 4 GB no eMMC..."
if [ ! -f /swapfile ]; then
  fallocate -l 4G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon -p 10 /swapfile
  grep -q "/swapfile" /etc/fstab || echo "/swapfile none swap sw,pri=10 0 0" >> /etc/fstab
fi

echo "[2/5] Ajustando memoria, earlyoom e logs em RAM..."
cat <<EOF > /etc/sysctl.d/99-lowram.conf
vm.swappiness=100
vm.vfs_cache_pressure=50
vm.page-cluster=0
EOF
sysctl --system

mkdir -p /etc/systemd/journald.conf.d
cat <<EOF > /etc/systemd/journald.conf.d/volatile.conf
[Journal]
Storage=volatile
RuntimeMaxUse=16M
EOF

systemctl enable --now earlyoom

echo "[3/5] Criando atalho YouTube Lite..."
mkdir -p /usr/share/applications
cat <<EOF > /usr/share/applications/youtube-lite.desktop
[Desktop Entry]
Name=YouTube Lite
Comment=YouTube em janela limpa sem gastar RAM
Exec=falkon https://m.youtube.com
Icon=video-display
Terminal=false
Type=Application
Categories=Network;AudioVideo;
EOF

echo "[4/5] Configurando Openbox (menu, atalhos e Ctrl+Alt+X)..."
mkdir -p ~/.config/openbox

cat <<EOF > ~/.config/openbox/rc.xml
<?xml version="1.0" encoding="UTF-8"?>
<openbox_config xmlns="http://openbox.org/3.4/config">
  <keyboard>
    <keybind key="C-A-x">
      <action name="Execute"><command>xkill</command></action>
    </keybind>
  </keyboard>
</openbox_config>
EOF

cat <<EOF > ~/.config/openbox/menu.xml
<?xml version="1.0" encoding="UTF-8"?>
<openbox_menu xmlns="http://openbox.org/3.4/menu">
  <menu id="root-menu" label="LiteGameOS">
    <item label="Roblox (Sober - Modo Turbo)"><action name="Execute"><command>gamemoderun flatpak run org.vinegarhq.Sober</command></action></item>
    <item label="YouTube Lite"><action name="Execute"><command>falkon https://m.youtube.com</command></action></item>
    <item label="Navegador Falkon"><action name="Execute"><command>falkon</command></action></item>
    <item label="Gerenciador de Arquivos"><action name="Execute"><command>pcmanfm</command></action></item>
    <item label="Terminal"><action name="Execute"><command>xterm</command></action></item>
    <separator />
    <item label="Reiniciar"><action name="Restart" /></item>
    <item label="Desligar"><action name="Execute"><command>systemctl poweroff</command></action></item>
  </menu>
</openbox_menu>
EOF

echo "exec openbox-session" > ~/.xinitrc

echo "[5/5] Instalando Sober (Roblox) via Flathub..."
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -y flathub org.vinegarhq.Sober

echo "Pronto! Digite 'startx' para entrar no Openbox."
