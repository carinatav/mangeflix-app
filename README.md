# 🎬 MangeFlix — App Mobile (Flutter)

App iOS/Android que consome a API Django REST do MangeFlix: cadastro, login com JWT e catálogo de filmes.

- Telas: `LoginScreen`, `CadastroScreen` e **`MoviesScreen` (StatefulWidget)**
- `ListView` + `Card` + `Image` + `Text`, indicadores de carregamento e mensagens de erro
- Filmes buscados **de novo da API sempre que a tela abre** (inclusive após reiniciar o app) + “puxar para atualizar”
- Sessão salva com `shared_preferences` (reabre direto no catálogo)

> 📄 O relatório passo a passo pedido na atividade está em [`RELATORIO.md`](RELATORIO.md).

## ✅ Pré-requisitos (Mac)
- Flutter instalado (`flutter doctor` sem erros em Xcode)
- Xcode + CocoaPods (`brew install cocoapods`)
- Backend rodando (`../backend/iniciar.sh`)

## ▶️ 1ª vez — gerar a pasta `ios/`

```bash
./configurar_ios.sh
```

Ele roda `flutter create` (gera `ios/` e `android/`), libera HTTP para a API local no `Info.plist` e faz o `flutter pub get`.

## 📱 Rodar no Simulador

```bash
open -a Simulator
flutter run
```
No simulador, `localhost` é o próprio Mac — não precisa configurar nada.

## 📱 Rodar no seu iPhone

1. Conecte o iPhone no Mac por cabo (Mac e iPhone **no mesmo Wi-Fi**).
2. No iPhone: **Ajustes → Privacidade e Segurança → Modo de Desenvolvedor → Ativar** (reinicia).
3. Assinatura (só 1 vez):
   ```bash
   open ios/Runner.xcworkspace
   ```
   Em **Runner → Signing & Capabilities**: marque *Automatically manage signing*, escolha seu **Team** (seu Apple ID — conta gratuita serve) e, se reclamar, troque o *Bundle Identifier* para algo único, ex. `br.senai.mangeflix.seunome`.
4. Rode:
   ```bash
   ./rodar_iphone.sh
   ```
   O script descobre o IP do Mac e executa `flutter run --dart-define=API_URL=http://<IP>:8000/api`.
5. Na 1ª abertura: em **Ajustes → Geral → VPN e Gerenciamento de Dispositivos**, confie no seu certificado de desenvolvedor; e toque **Permitir** quando o app pedir acesso à **rede local**.

> Se aparecer “Não foi possível conectar à API”, confira se o backend está rodando com `0.0.0.0:8000` (o `iniciar.sh` já faz isso) e se o firewall do macOS permite conexões para o Python.

## 🧪 Testes

```bash
flutter analyze
flutter test
```

## 🗂️ Estrutura

```
lib/
  main.dart                 MaterialApp + rotas (decide login ou catálogo)
  theme.dart                cores, tipografia e campos padronizados
  config/api_config.dart    URL da API (--dart-define=API_URL)
  config/rotas.dart
  models/filme.dart
  services/api_service.dart POST /api/token/, POST /api/usuarios/cadastro/, GET /api/filmes/
  screens/login_screen.dart, cadastro_screen.dart, movies_screen.dart
  widgets/filme_card.dart, logo_mangeflix.dart, mensagem_erro.dart
test/                       testes de modelo e de widgets
```

## 🌿 Branches
- `master` → produção · `dev` → desenvolvimento
