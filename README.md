# Easy Asset — App Mobile

Aplicativo Android do **Easy Asset**, o sistema de gestão de laboratórios e ativos do Projeto Integrador IV (ADS, SENAI Roberto Mange). Feito em **Flutter**, consome a mesma API REST do [back-end Django](https://github.com/MiguelSantos1910/ProjetoIntegrador_Backend) usada pelo [painel web](https://github.com/MiguelSantos1910/ProjetoIntegrador_Frontend).

O app leva a operação até o laboratório: **identifica o equipamento pelo QR Code**, mostra **o modelo 3D do ativo com os dados presos a ele** sobre a imagem da câmera, **abre e acompanha chamados de manutenção** e mostra **em que sala** cada ativo está. As permissões são decididas pela API; o app só esconde o que o papel do usuário não pode usar.

**API padrão:** `https://miguel1910.pythonanywhere.com/api` (publicada, com HTTPS). Para usar outra, veja [Executando o app](#executando-o-app).

## Sumário

- [Funcionalidades](#funcionalidades)
- [Papéis e permissões no app](#papéis-e-permissões-no-app)
- [Tecnologias](#tecnologias)
- [Arquitetura](#arquitetura)
- [Estrutura do projeto](#estrutura-do-projeto)
- [Modelos 3D](#modelos-3d)
- [Executando o app](#executando-o-app)
- [Gerando o APK](#gerando-o-apk)
- [Usuários de teste](#usuários-de-teste)
- [Endpoints da API usados](#endpoints-da-api-usados)
- [Permissões do Android](#permissões-do-android)
- [Requisitos do plano atendidos](#requisitos-do-plano-atendidos)
- [Evidências](#evidências)
- [Limitações conhecidas](#limitações-conhecidas)
- [Créditos e licenças](#créditos-e-licenças)
- [Repositórios](#repositórios)

## Funcionalidades

### Login e cadastro
- Login com usuário e senha (JWT). Mensagens claras para senha errada, **bloqueio após 5 tentativas** e falta de conexão.
- Cadastro público (nome, usuário, e-mail e senha): toda conta nasce como **aluno**. Os erros de validação da API (senha fraca, usuário já existente) aparecem embaixo de cada campo.

### Início (dashboard)
- Saudação com o nome do usuário.
- **Resumo dos ativos** (total, disponíveis, em manutenção e devolvidos) e gráficos por status.
- **Chamados em aberto**: os 5 mais recentes, com atalho para a lista completa.
- **Movimentações recentes**: os últimos eventos do histórico dos ativos (cadastro, manutenção, devolução, inativação, reativação e retorno ao uso), com quem fez e quando.

### Escanear QR Code
- Câmera com moldura de leitura, lanterna e troca de câmera.
- Ao ler o QR do ativo (gerado no painel web), consulta a API e mostra **sobre a câmera** o nome, o status, o tipo, o patrimônio e o local.
- **Modelo 3D sobre a câmera:** se o tipo do ativo tem modelo, ele aparece com fundo transparente sobre a imagem, com etiquetas presas ao modelo (**tipo**, **status**, **patrimônio** e **sala**). Arrastar gira, pinça dá zoom e o botão ⤢ abre o modelo em **tela cheia**. Detalhes em [Modelos 3D](#modelos-3d).
- Professor e suporte podem **abrir um chamado** direto do resultado.
- Reconhece QR de outros sistemas ("QR Code não reconhecido") sem consultar a API.
- **Digitar código**: consulta convencional quando a câmera não funciona ou a permissão é negada.

### Ativos
- Lista em cards, com busca por nome, patrimônio, tipo, sala ou código QR, e filtro por status (inativos ocultos por padrão).
- Detalhe do ativo com tipo, patrimônio, local, código QR e datas, e botão **Abrir chamado**.

### Chamados (ordens de manutenção)
- **Abrir chamado**: escolha do ativo (lista com busca), descrição, responsável e custo estimado. Opção de marcar o ativo como **"Em manutenção"**, o que registra a movimentação no histórico.
- **Acompanhar chamados**: lista com filtros (abertos, por status ou todos) e busca por número, ativo, descrição ou responsável.
- **Detalhe do chamado**: dados do ativo, responsável, datas, custo, descrição e **histórico** (linha do tempo dos logs). Professor e suporte podem **iniciar o atendimento**, **concluir** (com a opção de devolver o ativo ao uso) ou **cancelar**.

### Localizar ativo
- Busca um ativo e mostra **em que sala ele está**.
- Lista as salas com a quantidade de ativos e o resumo por status; tocar numa sala lista os ativos dela.
- Professor e suporte podem **mover o ativo de sala**.

### Configurações
- Perfil (nome, usuário, e-mail e papel). Nome e e-mail são editáveis só pelo professor, como no back-end.
- **Alterar a própria senha** (todos os papéis), com as regras de força da API.
- **Conexão**: servidor da API em uso e botão **Testar conexão** (mostra "Online · N ms" ou "Sem resposta").
- Sobre o app e **Sair da conta** (invalida a sessão também no servidor).

## Papéis e permissões no app

| Ação | Aluno | Suporte | Professor |
|---|:-:|:-:|:-:|
| Consultar ativos, chamados, salas e histórico | ✅ | ✅ | ✅ |
| Ler QR Code e ver os dados do ativo | ✅ | ✅ | ✅ |
| Abrir chamado | ❌ | ✅ | ✅ |
| Iniciar, concluir ou cancelar chamado | ❌ | ✅ | ✅ |
| Mover ativo de sala | ❌ | ✅ | ✅ |
| Editar nome e e-mail do perfil | ❌ | ❌ | ✅ |
| Alterar a própria senha | ✅ | ✅ | ✅ |

Quem decide de verdade é a API, que responde `403` a qualquer operação não permitida. O app lê o papel em `GET /api/contas/me/` só para esconder os botões.

## Tecnologias

| Tecnologia | Uso |
|---|---|
| Flutter 3.47 / Dart 3.12 | Aplicativo Android |
| [provider](https://pub.dev/packages/provider) | Estado da sessão (tokens e usuário logado) |
| [http](https://pub.dev/packages/http) | Chamadas à API REST |
| [mobile_scanner](https://pub.dev/packages/mobile_scanner) | Câmera e leitura do QR Code |
| [flutter_svg](https://pub.dev/packages/flutter_svg) | Ícone do Easy Asset |
| [model_viewer_plus](https://pub.dev/packages/model_viewer_plus) | Modelo 3D (`.glb`) do ativo, com etiquetas, sobre a câmera |

## Arquitetura

```text
 presentation/pages      telas (uma por rota)
 presentation/widgets    componentes reutilizáveis (FormData, BotaoApp, CardApp,
                         CardChamado, StatusBadge, LinhaDetalhe...)
 presentation/providers  SessaoProvider: tokens, usuário, papel, login e logout
        │
        ▼
 data/repositories       AtivosService, OrdensService, UsuariosService (HTTP)
 data/models             Ativo, OrdemManutencao, LogOrdem, Movimentacao, Usuario
        │
        ▼
 core/api                ApiConfig (URL da API) e ApiException (erros prontos)
        │  HTTP + JWT
        ▼
 API Django (back-end)
```

- **Sessão:** o `SessaoProvider` guarda os tokens **só em memória** (fechou o app, é preciso entrar de novo). O método `comToken` envia o token em cada chamada e, se a API responder `401`, **renova o token** e repete; se não der, encerra a sessão e volta ao login.
- **Erros:** os serviços lançam `ApiException` com uma mensagem pronta e os erros por campo do Django REST Framework, que as telas mostram embaixo de cada campo.
- **Acentos:** as respostas são decodificadas em UTF-8 de forma explícita, porque a API não envia o charset.

## Estrutura do projeto

```text
lib/
├── core/
│   ├── api/                 # api_config.dart (URL), api_exception.dart
│   └── utils/               # formatar_data.dart
├── data/
│   ├── models/              # modelos da API
│   └── repositories/        # serviços HTTP
├── presentation/
│   ├── pages/               # login, cadastro, homePage, ativos, qrCode, modelo3d,
│   │                        # ordemServico, statusOrdem, localizador, configuracoes
│   ├── providers/           # sessao_provider.dart
│   └── widgets/
│       ├── layout/          # MainLayout (barra de navegação inferior)
│       └── shared/          # componentes reutilizáveis e tema
│                            # (modelo3d/: visualizador 3D com etiquetas)
├── assets/
│   └── modelos3d/           # um .glb por tipo de ativo (ver Modelos 3D)
├── routes/                  # routes.dart (rotas protegidas pela sessão)
└── main.dart
android/                     # projeto Android (manifesto e Gradle)
```

## Modelos 3D

Ao ler o QR Code, o app mostra sobre a câmera o **modelo 3D do tipo do ativo**, com quatro etiquetas presas a ele:

| Etiqueta | Posição no modelo | Dado |
|---|---|---|
| Tipo | em cima | Gabinete, Monitor, Teclado ou Mesa |
| Status | à direita | Ativo, Em manutenção, Devolvido ou Inativo (ponto na cor do status) |
| Patrimônio | à esquerda | número de patrimônio, ou "Não informado" |
| Sala | embaixo, na frente | sala onde o ativo está |

As etiquetas acompanham o modelo quando ele gira; as que ficam atrás dele aparecem mais apagadas. A posição de cada uma é calculada pelo tamanho do próprio modelo quando ele termina de carregar, então **qualquer `.glb` funciona sem ajuste no código**. O botão ⤢ abre o modelo em tela cheia (rota `/modelo-3d`).

### Onde ficam os arquivos

Há **um modelo por tipo de ativo**, embutido no app (funciona sem internet):

```text
lib/assets/modelos3d/
├── gabinete.glb
├── monitor.glb
├── teclado.glb
└── mesa.glb
```

| Tipo | Arquivo | Situação |
|---|---|---|
| Gabinete | `gabinete.glb` | ✅ (modelo provisório de placa-mãe, ~12 MB) |
| Teclado | `teclado.glb` | ✅ (~2,4 MB) |
| Monitor | `monitor.glb` | ❌ ainda não adicionado |
| Mesa | `mesa.glb` | ❌ ainda não adicionado |

Se o tipo não tem arquivo, o scanner funciona como antes (moldura e dados no painel) e a tela cheia mostra "Modelo 3D indisponível".

### Adicionar ou trocar um modelo

1. Exporte o modelo em **`.glb`** (glTF binário). Um `.gltf` com `.bin` e texturas separados precisa ser convertido para `.glb`.
2. Salve em `lib/assets/modelos3d/` com o nome do tipo, **em minúsculas e sem acento** (`monitor.glb`, `mesa.glb`...).
3. Pare o app e rode de novo (`flutter run`) ou gere um novo APK. O hot reload não carrega assets novos.

Cuidados:

- **Tamanho:** cada `.glb` entra inteiro no APK. Prefira arquivos de até ~3 MB: no Blender, use o modificador **Decimate** (ratio 0,2 a 0,3) ou rode `npx @gltf-transform/cli optimize entrada.glb saida.glb`. Evite compressão Draco/Meshopt: o decodificador seria baixado da internet na hora de abrir o modelo.
- **Tudo o que está na pasta vai para o APK.** Os originais ficam em `modelos3d_originais/` (fora de `lib/`), que não é empacotada.
- Para um modelo **por ativo** (e não por tipo), seria preciso um campo de arquivo no back-end; hoje não existe.

## Executando o app

### Pré-requisitos

- Flutter 3.47 ou mais recente (`flutter doctor` com o **Android toolchain** em ✓)
- Android SDK (instalado pelo Android Studio)
- Celular Android com depuração USB, ou um emulador
- Acesso à internet (API publicada) ou o [back-end](https://github.com/MiguelSantos1910/ProjetoIntegrador_Backend) rodando localmente

### Passo a passo

```bash
# 1. Dependências
flutter pub get

# 2. Rodar com a API publicada (padrão, não precisa de --dart-define)
flutter run
```

Para usar o **back-end local**, deixe-o acessível pela rede e informe o endereço com `--dart-define`:

```bash
# na pasta do back-end
python manage.py runserver 0.0.0.0:8000

# na pasta do app
flutter run --dart-define=API_URL=http://10.0.2.2:8000/api       # emulador
flutter run --dart-define=API_URL=http://192.168.0.10:8000/api   # celular na mesma rede (IP do computador)
```

No navegador (`flutter run -d chrome`), a API precisa liberar a origem do app no CORS. Use uma porta fixa (`--web-port=5555`) e inclua `http://localhost:5555` em `CORS_ALLOWED_ORIGINS` no `.env` da API. No Android isso não é necessário.

Para o app e o painel web mostrarem os mesmos dados, os dois precisam apontar para **a mesma API**. Em **Configurações → Conexão** o app mostra o endereço em uso e permite testar a conexão.

## Gerando o APK

```bash
flutter build apk --release --dart-define=API_URL=https://miguel1910.pythonanywhere.com/api
# arquivo gerado: build/app/outputs/flutter-apk/app-release.apk (cerca de 85 MB, com os modelos 3D)

# opcional: um APK por tipo de processador (menor, cerca de 30 MB)
flutter build apk --release --split-per-abi --dart-define=API_URL=https://miguel1910.pythonanywhere.com/api
# use o app-arm64-v8a-release.apk na maioria dos celulares atuais
```

Para instalar, copie o `.apk` para o celular, abra o arquivo e permita a instalação de fonte desconhecida **só para ele**. Na primeira leitura de QR, permita o uso da câmera.

## Usuários de teste

Use uma conta de cada papel. As mesmas contas valem no painel web, desde que os dois usem a mesma API.

| Usuário sugerido | Papel |
|---|---|
| `professor_teste` | `PROFESSOR` |
| `suporte_teste` | `SUPORTE` |
| `aluno_teste` | `ALUNO` |

As contas são criadas pelo terminal do back-end (comandos na seção [Usuários de teste](https://github.com/MiguelSantos1910/ProjetoIntegrador_Backend#usuários-de-teste) do README dele) ou pela tela de **cadastro** do app (toda conta nasce aluno; o professor muda o papel no painel web, em Perfis). As senhas **não ficam no repositório** e são entregues à banca separadamente.

## Endpoints da API usados

| Tela | Método e endpoint |
|---|---|
| Login | `POST /api/token/`, `POST /api/token/refresh/`, `GET /api/contas/me/` |
| Cadastro | `POST /api/contas/usuarios/` |
| Início | `GET /api/ativos/`, `GET /api/ordens_manutencao/`, `GET /api/historico/` |
| Escanear QR | `GET /api/ativos/?codigo_qr=<código>` |
| Ativos | `GET /api/ativos/` |
| Abrir chamado | `POST /api/ordens_manutencao/`, `PATCH /api/ativos/<id>/` (status) |
| Detalhe do chamado | `GET /api/ordens_manutencao/<id>/`, `GET /api/ordens_manutencao/<id>/logs/`, `PATCH /api/ordens_manutencao/<id>/` (status), `GET /api/ativos/<id>/` |
| Localizar ativo | `GET /api/ativos/`, `PATCH /api/ativos/<id>/` (sala) |
| Configurações | `PATCH /api/contas/usuarios/<id>/`, `PATCH /api/contas/usuarios/<id>/senha/`, `GET /api/health/` |
| Sair | `POST /api/contas/logout/` |

A documentação completa da API está no [README do back-end](https://github.com/MiguelSantos1910/ProjetoIntegrador_Backend#endpoints-da-api).

## Permissões do Android

| Permissão | Por quê |
|---|---|
| `INTERNET` | Chamadas à API |
| `CAMERA` | Leitura do QR Code (pedida na primeira leitura) |
| `usesCleartextTraffic="true"` | Libera HTTP **só para testar com o back-end local** (`http://10.0.2.2:8000`). A API publicada usa HTTPS; para um build apenas de produção, essa linha pode sair (R9 em `docs/seguranca.md` do back-end). |

O app não pede localização nem outros dados do aparelho.

## Requisitos do plano atendidos

**1.3.2 Aplicações Mobile**

| Entrega | Onde |
|---|---|
| Tela de login e acesso ao sistema | Login |
| Leitura de QR Code para identificar o ativo | Escanear QR |
| Consulta com nome, patrimônio, local e situação | Escanear QR, Ativos e Localizar ativo |
| Registro de uma ação (movimentação ou ordem de serviço) | Abrir chamado (com a movimentação "Em manutenção") e ações do detalhe do chamado |
| Arquivo instalável e instruções | [Gerando o APK](#gerando-o-apk) |

**1.3.6 Realidade Aumentada**

| Entrega | Onde |
|---|---|
| Reconhecer um código associado a um ativo | Escanear QR |
| Três ou mais informações sobre a imagem da câmera | Nome, status, tipo, patrimônio e local |
| Objeto virtual sobre a câmera | Modelo 3D do tipo do ativo, com tipo, status, patrimônio e sala presos a ele ([Modelos 3D](#modelos-3d)) |
| Dados pela API | `GET /api/ativos/?codigo_qr=` |
| Consulta convencional como alternativa | Digitar código, Ativos e Localizar ativo |

## Evidências

Prints do app (login, leitura do QR com o modelo 3D e as etiquetas sobre a câmera, consulta por código, chamado aberto pelo app, visão do aluno e a ação aparecendo no painel web) estão em [`docs/evidencias/`](docs/evidencias/README.md), com o critério do plano que cada um comprova e a tabela para registrar o teste em um celular Android.

## Limitações conhecidas

- **`usesCleartextTraffic` ligado** para permitir testes com o back-end local em HTTP; a API publicada usa HTTPS (ver permissões acima).
- **Sem testes automatizados** no app; a validação das regras e permissões está nos testes do back-end.
- **Sessão só em memória:** ao fechar o app, é preciso entrar de novo.
- **APK de demonstração:** o `applicationId` ainda é `com.example.mobile_integrador` e o build de release usa a chave de depuração. Para publicar em loja, é preciso trocar o identificador e assinar com uma chave própria.
- **"Responsável" do ativo** não existe na API; o app mostra o local (sala) e a situação.
- **Resumo da Home:** os cards por status não incluem os ativos inativos.
- **Modelos 3D:** um modelo por tipo (não por ativo). Monitor e mesa ainda não têm modelo, e o do gabinete é provisório (placa-mãe, ~12 MB). O modelo fica **sobreposto** à câmera, no espaço livre da tela: não é ancorado na posição do QR nem acompanha o movimento do celular.
- **Visualizador 3D** usa o WebView do Android; em emuladores ou aparelhos muito antigos, sem WebView atualizado, o modelo pode não aparecer.

## Créditos e licenças

- Flutter e Dart: BSD-3-Clause.
- Pacotes: provider (MIT), http (BSD-3-Clause), mobile_scanner (BSD-3-Clause; no Android usa o Google ML Kit, sob os termos do Google), flutter_svg (MIT), model_viewer_plus (Apache 2.0; inclui o `<model-viewer>` do Google, Apache 2.0), cupertino_icons (MIT), flutter_launcher_icons (MIT).
- Fonte Roboto e Material Icons: Apache 2.0.
- Ícone e logo do Easy Asset: identidade visual do projeto (`lib/assets/`).
- Modelos 3D (`lib/assets/modelos3d/`): **preencher a origem e a licença de cada arquivo** (autor, site e licença, ex.: CC BY 4.0) antes da entrega.
- Os dados mostrados nas demonstrações são fictícios.

## Repositórios

| Parte | Repositório |
|---|---|
| App mobile (este) | https://github.com/MiguelSantos1910/ProjetoIntegrador_Mobile |
| Back-end (API) | https://github.com/MiguelSantos1910/ProjetoIntegrador_Backend |
| Painel web | https://github.com/MiguelSantos1910/ProjetoIntegrador_Frontend |

**Projeto:** Easy Asset, Projeto Integrador IV, ADS, SENAI Roberto Mange.
