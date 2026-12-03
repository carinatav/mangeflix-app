# Relatório — MangeFlix Mobile (Flutter + Django REST Framework)

**Atividade:** Situação de Aprendizagem — Aplicativo mobile MangeFlix
**Tecnologias:** Python 3, Django 5, Django REST Framework, SimpleJWT, SQLite, Flutter/Dart
**Repositórios:** `mangeflix-backend` (API) e `mangeflix-app` (aplicativo)

---

## 1. Visão geral da solução

```
┌──────────────┐   HTTP + JSON (GET/POST)   ┌────────────────────┐    ORM    ┌─────────┐
│  App Flutter │ ─────────────────────────▶ │ API Django REST    │ ────────▶ │ SQLite  │
│  (iPhone)    │ ◀───────────────────────── │ (JWT / SimpleJWT)  │ ◀──────── │         │
└──────────────┘     token Bearer JWT       └────────────────────┘           └─────────┘
```

| Método | Endpoint | Função |
|---|---|---|
| POST | `/api/usuarios/cadastro/` | Cadastrar um novo usuário |
| POST | `/api/token/` | Autenticar e retornar o token JWT |
| GET | `/api/filmes/` | Listar os filmes disponíveis |

---

## 2. Passo a passo — configuração e execução do backend Django

### 2.1 Criação do ambiente virtual Python

```bash
cd mangeflix-backend
python3 -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
```

O ambiente virtual isola as bibliotecas do projeto das demais instaladas no computador.

### 2.2 Instalação do Django e do Django REST Framework

```bash
pip install -r requirements.txt
```

Conteúdo do `requirements.txt`:

```
Django>=5.1,<6
djangorestframework>=3.15
djangorestframework-simplejwt>=5.3   # autenticação JWT
django-cors-headers>=4.4             # permite chamadas do frontend web
python-dotenv>=1.0                   # lê o arquivo .env
whitenoise>=6.7                      # serve os pôsteres estáticos
```

Projeto e apps foram criados com:

```bash
django-admin startproject config .
python manage.py startapp usuarios
python manage.py startapp filmes
```

E registrados em `config/settings.py`:

```python
INSTALLED_APPS = [
    ...,
    "rest_framework",
    "rest_framework_simplejwt",
    "corsheaders",
    "usuarios",
    "filmes",
]
```

### 2.3 Configuração do banco de dados

O banco é **SQLite**, configurado em `settings.py`:

```python
DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.sqlite3",
        "NAME": BASE_DIR / os.getenv("DJANGO_DB_NAME", "db.sqlite3"),
    }
}
```

Dados sensíveis ficam no arquivo `.env` (não versionado), a partir do modelo `.env.example`:

```bash
cp .env.example .env
```

Criação das tabelas e carga dos filmes:

```bash
python manage.py makemigrations
python manage.py migrate
```

A migração `filmes/migrations/0002_carregar_filmes.py` cadastra automaticamente os filmes do JSON de referência
(`https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json`) mais 5 comédias extras (Se Beber, Não Case!, As Branquelas, Gente Grande, Superbad: É Hoje e Minha Mãe é uma Peça).
Também é possível reimportar direto do GitHub:

```bash
python manage.py importar_filmes
```

O comando converte os campos do JSON (`nome`, `duração`, `ano de lançamento`, `nota`) para o modelo `Filme`
(`titulo`, `duracao`, `ano_lancamento`, `nota`).

### 2.4 Criação dos modelos, serializers, views e rotas

**Modelo** (`filmes/models.py`):

```python
class Filme(models.Model):
    titulo = models.CharField(max_length=200, unique=True)
    sinopse = models.TextField(blank=True)
    genero = models.CharField(max_length=100, blank=True)
    ano_lancamento = models.PositiveIntegerField()
    duracao = models.CharField(max_length=50, blank=True)
    nota = models.DecimalField(max_digits=3, decimal_places=1, default=0)
    imagem = models.CharField(max_length=500)
```

Os usuários usam o modelo nativo `django.contrib.auth.models.User` (senha armazenada com hash).

**Serializers:**
- `usuarios/serializers.py` → `CadastroSerializer` (valida campos obrigatórios, e-mail único, confirmação de senha e força da senha) e `LoginSerializer` (aceita usuário ou e-mail e gera o JWT).
- `filmes/serializers.py` → `FilmeSerializer` (converte o caminho do pôster em URL absoluta, necessário para o iPhone).

**Views:**
- `CadastroView` (`CreateAPIView`) e `LoginView` (`APIView`) em `usuarios/views.py`.
- `FilmeViewSet` (`ReadOnlyModelViewSet`) em `filmes/views.py`.

**Rotas** (`config/urls.py` → `usuarios/urls.py` e `filmes/urls.py`):

```python
path("usuarios/cadastro/", CadastroView.as_view()),
path("token/", LoginView.as_view()),
path("token/refresh/", TokenRefreshView.as_view()),
router.register("filmes", FilmeViewSet)
```

### 2.5 Configuração da autenticação

```python
REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": (
        "rest_framework_simplejwt.authentication.JWTAuthentication",
    ),
    "DEFAULT_PERMISSION_CLASSES": ("rest_framework.permissions.IsAuthenticated",),
}
SIMPLE_JWT = {
    "ACCESS_TOKEN_LIFETIME": timedelta(minutes=60),
    "REFRESH_TOKEN_LIFETIME": timedelta(days=7),
    "AUTH_HEADER_TYPES": ("Bearer",),
}
```

O login valida as credenciais com `django.contrib.auth.authenticate` e devolve `access` e `refresh`.
Em caso de erro a API responde **401** com `{"detail": "Usuário ou senha inválidos."}`.

### 2.6 Execução e testes da API

Execução (aceitando conexões da rede para o iPhone):

```bash
python manage.py runserver 0.0.0.0:8000
```

> Atalho: `./iniciar.sh` faz os passos 2.1 a 2.6 e mostra o IP do Mac.

**Testes manuais (curl) — saídas reais:**

```bash
$ curl -X POST http://localhost:8000/api/usuarios/cadastro/ -H "Content-Type: application/json" \
  -d '{"nome":"Ana","username":"ana_app","email":"ana_app@email.com","password":"Senha#2026","password2":"Senha#2026"}'
{"mensagem":"Cadastro realizado com sucesso!","usuario":{"id":5,"username":"ana_app","nome":"Ana","email":"ana_app@email.com"}}

$ curl -X POST http://localhost:8000/api/token/ -H "Content-Type: application/json" \
  -d '{"username":"ana_app","password":"Senha#2026"}'
{"access":"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...","refresh":"eyJ...","usuario":{...}}

$ curl -X POST http://localhost:8000/api/token/ -d '{"username":"ana_app","password":"x"}' ...
{"detail":"Usuário ou senha inválidos."}   HTTP 401

$ curl http://localhost:8000/api/filmes/
[ ... 12 filmes ..., {
  "id": 13, "titulo": "Se Beber, Não Case!", "genero": "Comédia",
  "ano_lancamento": 2009, "duracao": "1h40min", "nota": "4.5",
  "imagem": "https://m.media-amazon.com/images/M/...jpg", ... } ]
```

**Testes automatizados** (`python manage.py test -v 2`) — log da execução:

```
test_cada_usuario_ve_apenas_os_seus ... ok
test_catalogo_indica_favorito_do_usuario ... ok
test_favoritos_exige_autenticacao ... ok
test_nao_permite_favorito_duplicado ... ok
test_nao_remove_favorito_de_outro_usuario ... ok
test_remover_favorito ... ok
test_usuario_ignorado_no_corpo_da_requisicao ... ok
test_catalogo_tem_pelo_menos_10_filmes ... ok
test_detalhe_filme ... ok
test_filmes_novos_no_catalogo ... ok
test_imagem_relativa_vira_url_absoluta ... ok
test_normaliza_json_do_professor ... ok
test_cadastro_mobile_gera_username_pelo_email ... ok
test_cadastro_web_cria_usuario ... ok
test_campos_obrigatorios ... ok
test_email_duplicado ... ok
test_senhas_diferentes_retorna_erro ... ok
test_credenciais_invalidas ... ok
test_endpoint_token_mobile ... ok
test_login_com_email ... ok
test_login_com_usuario ... ok
----------------------------------------------------------------------
Ran 22 tests in 4.5s
OK
```

### 2.7 Integração do aplicativo Flutter com o backend

1. **URL da API** configurável em `lib/config/api_config.dart`:
   ```dart
   static const String baseUrl = String.fromEnvironment(
     'API_URL', defaultValue: 'http://localhost:8000/api');
   ```
   No iPhone físico, `localhost` é o próprio celular, então o app é executado com o IP do Mac:
   ```bash
   flutter run --dart-define=API_URL=http://192.168.0.10:8000/api   # ou ./rodar_iphone.sh
   ```
2. **Permissão de HTTP local no iOS** (`ios/Runner/Info.plist`, aplicada pelo `configurar_ios.sh`):
   `NSAppTransportSecurity → NSAllowsArbitraryLoads / NSAllowsLocalNetworking = true` e
   `NSLocalNetworkUsageDescription`.
3. **Pacote `http`** em `lib/services/api_service.dart`:
   - `login()` → `POST /api/token/`, salva o token com `shared_preferences`;
   - `cadastrar()` → `POST /api/usuarios/cadastro/`;
   - `listarFilmes()` → `GET /api/filmes/` com `Authorization: Bearer <token>`.
   - Erros de conexão, tempo esgotado, 401 e validação viram mensagens amigáveis (`ApiException`).
4. **Tela `MoviesScreen` (StatefulWidget)**: em `initState()` chama `listarFilmes()`; por isso os filmes são
   recuperados da API sempre que a tela é carregada, inclusive após reiniciar o app. Mostra
   `CircularProgressIndicator` durante a requisição, tela de erro com “Tentar novamente” e
   `RefreshIndicator` (puxar para atualizar). Cada filme é um `Card` com `Image.network` (pôster), título,
   duração, ano de lançamento e nota (estrelas), dentro de um `ListView.builder`.

---

## 3. Aplicativo — telas e navegação

| Tela | Arquivo | Destaques |
|---|---|---|
| Login | `screens/login_screen.dart` | campos usuário/senha, validação, loading no botão, erro de credenciais, link para cadastro |
| Cadastro | `screens/cadastro_screen.dart` | nome, usuário, e-mail, senha e confirmação; erros da API exibidos (ex.: e-mail já cadastrado) |
| Catálogo | `screens/movies_screen.dart` | `MoviesScreen` (StatefulWidget), `ListView` + `Card`, loading, erro, atualizar, sair |

Fluxo: **Login → (Cadastro → Login) → Catálogo → Sair → Login**. Se já houver token salvo, o app abre direto no catálogo.

**UX:** tema escuro com cor de destaque vermelha padronizada (`theme.dart`), tipografia com hierarquia
(título 26 / card 18 / informações 14), espaçamentos consistentes, ícones nas informações, layout
responsivo (1 coluna no celular, 2 colunas em telas largas) e `SafeArea` para o notch do iPhone.

---

## 4. Testes do aplicativo

```bash
flutter analyze
flutter test
```

- `test/filme_test.dart` — conversão do JSON da API para o modelo `Filme`.
- `test/widget_test.dart` — validação do login, navegação para o cadastro, `MoviesScreen` exibindo os filmes e tela de erro (usando um `ApiService` falso).

---

## 5. Versionamento (Git/GitHub)

```bash
git init -b master
git add . && git commit -m "feat: versão inicial"
git checkout -b dev
git remote add origin https://github.com/<usuario>/mangeflix-app.git
git push -u origin master dev
```

Cada repositório possui pipeline no GitHub Actions (`.github/workflows/ci.yml`) que roda análise e testes a cada push em `master` e `dev`.
