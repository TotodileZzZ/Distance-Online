#!/usr/bin/env bash
# Instala o servidor do Distance (Corecii/Distance-Server 0.4.0) no Linux x86_64.
#   bash instalar.sh /caminho/Distance.dll [--sem-servico]
# Pasta de destino: ~/distance-local (mude com DESTINO=...). Nao precisa de root.
set -euo pipefail
aqui="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
destino="${DESTINO:-$HOME/distance-local}"
dll="${1:-}"; servico=1; [ "${2:-}" = "--sem-servico" ] && servico=0
url=https://github.com/Corecii/Distance-Server/releases/download/package-0.4.0/ServerLinux.zip
soma=d2ab93dfeb35b7cbd8458e357b05fe8a40a89029def8f5221439d4d7e42b2fa9

case "$destino" in *[[:space:]]*) echo "A pasta de destino nao pode ter espacos."; exit 1;; esac
[ -f "$dll" ] || { echo "Uso: bash instalar.sh /caminho/Distance.dll  (gere com GerarDistanceDll.ps1 no Windows)"; exit 1; }
[ "$(uname -m)" = x86_64 ] || { echo "So funciona em x86_64."; exit 1; }
for p in curl unzip sha256sum; do command -v $p >/dev/null || { echo "Falta instalar: $p"; exit 1; }; done

mkdir -p "$destino/servidor-0.4.0" "$destino/dados/Plugins"
zip="$destino/ServerLinux-0.4.0.zip"
[ -f "$zip" ] && echo "$soma  $zip" | sha256sum -c --status || curl -fL -o "$zip" "$url"
echo "$soma  $zip" | sha256sum -c --status || { echo "O pacote baixado nao e o esperado."; exit 1; }
[ $servico = 1 ] && systemctl --user stop distance 2>/dev/null || true
unzip -qo "$zip" -d "$destino/servidor-0.4.0"
ln -sfn servidor-0.4.0/Server "$destino/atual"
chmod +x "$destino/atual/DistanceServer.x86_64"
install -m 600 "$dll" "$destino/atual/Distance.dll"
install -m 644 "$aqui/so-local.so" "$aqui/so-local.c" "$destino/"

# O pacote e uma versao de desenvolvimento da Unity: tira a depuracao aberta para a rede.
boot="$destino/atual/DistanceServer_Data/boot.config"
sed -i -E '/^(player-connection|wait-for-)/d' "$boot"

[ -f "$destino/dados/BasicAutoServer.json" ] || install -m 600 "$aqui/BasicAutoServer.json" "$destino/dados/"

if [ $servico = 1 ]; then
    mkdir -p "$HOME/.config/systemd/user"
    sed "s|@DESTINO@|$destino|g" "$aqui/distance.service" > "$HOME/.config/systemd/user/distance.service"
    systemctl --user daemon-reload
    systemctl --user enable --now distance
    echo "Ligado. Porta UDP 45671. Registro: $destino/dados/servidor.log"
    echo "Para ligar junto com o computador, sem entrar na conta: sudo loginctl enable-linger $USER"
else
    echo "Instalado em $destino, sem servico."
fi
