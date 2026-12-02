#!/usr/bin/env bash
# Gera as pastas nativas (ios/ e android/) e libera HTTP local para falar com o Django.
# Rode UMA vez, no Mac, dentro da pasta do app:  ./configurar_ios.sh
set -e
cd "$(dirname "$0")"

command -v flutter >/dev/null || { echo "❌ Flutter não encontrado. Instale: https://docs.flutter.dev/get-started/install/macos"; exit 1; }

if [ ! -d ios ] || [ ! -d android ]; then
  echo "▶ Gerando pastas nativas com flutter create..."
  flutter create --platforms=ios,android --org br.senai.mangeflix --project-name mangeflix_app .
fi

PLIST=ios/Runner/Info.plist
PB=/usr/libexec/PlistBuddy
echo "▶ Configurando Info.plist (HTTP local + permissão de rede local)..."
$PB -c "Delete :NSAppTransportSecurity" "$PLIST" 2>/dev/null || true
$PB -c "Add :NSAppTransportSecurity dict" "$PLIST"
$PB -c "Add :NSAppTransportSecurity:NSAllowsArbitraryLoads bool true" "$PLIST"
$PB -c "Add :NSAppTransportSecurity:NSAllowsLocalNetworking bool true" "$PLIST"
$PB -c "Delete :NSLocalNetworkUsageDescription" "$PLIST" 2>/dev/null || true
$PB -c "Add :NSLocalNetworkUsageDescription string 'O MangeFlix acessa a API na sua rede local para carregar os filmes.'" "$PLIST"
$PB -c "Set :CFBundleDisplayName MangeFlix" "$PLIST" 2>/dev/null || $PB -c "Add :CFBundleDisplayName string MangeFlix" "$PLIST"

MANIFEST=android/app/src/main/AndroidManifest.xml
if [ -f "$MANIFEST" ] && ! grep -q usesCleartextTraffic "$MANIFEST"; then
  echo "▶ Configurando AndroidManifest (internet + HTTP local)..."
  sed -i '' 's|<application|<uses-permission android:name="android.permission.INTERNET"/>\
    <application android:usesCleartextTraffic="true"|' "$MANIFEST"
fi

flutter pub get
echo ""
echo "✅ Pronto! Agora:"
echo "   Simulador: flutter run"
echo "   iPhone:    ./rodar_iphone.sh   (veja o README para a assinatura no Xcode)"
