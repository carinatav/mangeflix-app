#!/usr/bin/env bash
# Roda o app no iPhone apontando para a API Django no IP do Mac.
set -e
cd "$(dirname "$0")"
IP=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || true)
if [ -z "$IP" ]; then
  echo "❌ Não encontrei o IP do Mac. Conecte-se ao Wi-Fi ou rode:"
  echo "   flutter run --dart-define=API_URL=http://SEU_IP:8000/api"
  exit 1
fi
URL="http://$IP:8000/api"
echo "▶ API: $URL  (o backend precisa estar rodando com ./iniciar.sh)"
curl -s -o /dev/null -m 3 "$URL/filmes/" && echo "✔ API respondendo" || echo "⚠️  API não respondeu em $URL — inicie o backend antes."
flutter run --dart-define=API_URL="$URL" "$@"
