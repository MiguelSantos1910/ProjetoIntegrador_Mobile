# Evidências do app mobile

Prints que comprovam os critérios de **Aplicações Mobile** (1.3.2) e **Realidade Aumentada** (1.3.6) do plano de ensino. As evidências do painel web, da API, da segurança e do backup estão no [repositório do painel](https://github.com/MiguelSantos1910/ProjetoIntegrador_Frontend/tree/main/docs/evidencias).

## Como foram gerados

Em 05/12/2026, o código deste repositório foi compilado para web (`flutter build web`) e aberto no Chrome em tamanho de celular (412 × 915), ligado a uma API local com dados fictícios (`seed_ativos`) e contas de teste (`suporte_teste` e `aluno_teste`). A câmera foi simulada pelo Chrome com a **etiqueta QR gerada pelo painel** para o gabinete PAT-GAB-02, e o app **leu esse QR de verdade**.

Estes prints comprovam as telas e o fluxo integrado, mas **não substituem o teste em um celular Android**, pedido pelo plano de ensino. O registro desse teste fica no fim deste arquivo.

## Leitura do QR e Realidade Aumentada

| Print | O que mostra | Critério |
|---|---|---|
| [42-ra-modelo-3d](prints/42-ra-modelo-3d.png) | QR lido pela câmera e **modelo 3D sobre a imagem**, com as etiquetas **tipo, status, patrimônio e sala** presas ao modelo | RA: reconhece o ativo e mostra 3 ou mais informações sobre a câmera |
| [43-ra-tela-cheia](prints/43-ra-tela-cheia.png) | Modelo 3D em tela cheia, com as etiquetas | RA |
| [47-app-camera-indisponivel-alternativa](prints/47-app-camera-indisponivel-alternativa.png) | Câmera indisponível: o app orienta a digitar o código | RA: alternativa quando a RA falha |
| [48-app-digitar-codigo](prints/48-app-digitar-codigo.png) | Consulta convencional pelo **Digitar código** | RA: consulta convencional |
| [49-app-consulta-convencional](prints/49-app-consulta-convencional.png) | Ativo encontrado pelo código (monitor, sem modelo 3D): nome, tipo, patrimônio, local e status | Mobile: consulta do ativo |

## Login, consulta e ação registrada

| Print | O que mostra | Critério |
|---|---|---|
| [40-app-login](prints/40-app-login.png) | Tela de login | Mobile: login |
| [41-app-inicio](prints/41-app-inicio.png) | Dashboard com o resumo dos ativos | Mobile |
| [44-app-abrir-chamado](prints/44-app-abrir-chamado.png) | Abrir chamado a partir do ativo lido, já com o ativo selecionado | Mobile: ação registrada |
| [45-app-chamado-aberto](prints/45-app-chamado-aberto.png) | Chamado nº 6 registrado pelo app | Mobile: ação registrada |
| [46-app-detalhe-chamado](prints/46-app-detalhe-chamado.png) e [46b](prints/46b-app-detalhe-chamado-acoes.png) | Detalhe do chamado: ativo já "Em manutenção", histórico e ações de atendimento | Mobile |
| [55-web-historico-acao-do-app](prints/55-web-historico-acao-do-app.png) | No **painel web**, a "Manutenção do ativo" registrada pelo app (resp.: suporte_teste) | Integração app → API → painel |
| [50-app-ativos](prints/50-app-ativos.png) | Lista de ativos com busca e filtros por status | Mobile: consulta |
| [51-app-acompanhar-chamados](prints/51-app-acompanhar-chamados.png) | Acompanhar chamados, com o chamado aberto pelo app | Mobile |
| [52-app-localizar-ativo](prints/52-app-localizar-ativo.png) | Localizar ativo por sala | Mobile |
| [53-app-configuracoes](prints/53-app-configuracoes.png) | Perfil, papel e troca de senha | Mobile |

## Permissões por papel

| Print | O que mostra |
|---|---|
| [54-app-aluno-sem-abrir-chamado](prints/54-app-aluno-sem-abrir-chamado.png) | **Aluno**: vê o ativo e o modelo 3D, mas **sem o botão "Abrir chamado"** (comparar com o 42, do suporte) |

## Teste em dispositivo Android — *a equipe precisa fazer*

Instale o APK da release, leia o QR impresso de um gabinete ou teclado e preencha:

| Item | Resultado |
|---|---|
| Aparelho e versão do Android | |
| Versão do app (APK) | |
| Data do teste | |
| Leitura do QR | ☐ funcionou ☐ falhou |
| Modelo 3D e etiquetas | ☐ funcionou ☐ falhou |
| Digitar código | ☐ funcionou ☐ falhou |
| Abrir chamado | ☐ funcionou ☐ falhou |
| Observações | |

Salve os prints do celular nesta pasta com o prefixo `60-android-…`.
