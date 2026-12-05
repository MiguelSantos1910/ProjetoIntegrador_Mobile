import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import 'package:mobile_integrador/data/models/ativo.dart';
import 'package:mobile_integrador/presentation/widgets/shared/statusBadge/status_badge.dart';

/// Modelos 3D embutidos no app: um por tipo de ativo, em
/// `lib/assets/modelos3d/<tipo>.glb` (gabinete, monitor, teclado, mesa).
/// Para trocar um modelo, basta substituir o arquivo com o mesmo nome.
class Modelos3d {
  Modelos3d._();

  static Future<Set<String>>? _assets;

  static String caminho(String tipo) =>
      'lib/assets/modelos3d/${tipo.trim().toLowerCase()}.glb';

  /// Consulta a lista de assets do app (não lê o arquivo, que pode ser grande).
  static Future<bool> disponivel(String tipo) async {
    _assets ??= AssetManifest.loadFromAssetBundle(
      rootBundle,
    ).then((manifesto) => manifesto.listAssets().toSet());
    try {
      return (await _assets!).contains(caminho(tipo));
    } catch (_) {
      return false;
    }
  }
}

/// Visualizador do modelo 3D do ativo, com etiquetas presas ao modelo
/// (tipo, status, patrimônio e sala).
///
/// As etiquetas são posicionadas pela caixa delimitadora do modelo quando
/// ele termina de carregar, então funcionam com qualquer .glb.
/// Com [fundo] transparente, o modelo fica sobre o que estiver atrás
/// (ex.: a câmera do scanner).
class ModeloAtivo3d extends StatelessWidget {
  final Ativo ativo;
  final Color fundo;
  final bool etiquetas;
  final bool girarSozinho;

  const ModeloAtivo3d({
    super.key,
    required this.ativo,
    this.fundo = Colors.transparent,
    this.etiquetas = true,
    this.girarSozinho = false,
  });

  static const _escape = HtmlEscape();

  static String _hex(Color cor) {
    final rgb = cor.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0')}';
  }

  String _etiqueta({
    required String nome,
    required String lado,
    required String rotulo,
    required String valor,
    Color? corPonto,
  }) {
    final cor = corPonto == null ? '' : ' style="background:${_hex(corPonto)}"';
    return '''
<div class="etiqueta $lado" slot="hotspot-$nome" data-position="0m 0m 0m" data-visibility-attribute="visible">
  <span class="ponto"$cor></span>
  <div class="cartao"><small>${_escape.convert(rotulo)}</small><strong>${_escape.convert(valor)}</strong></div>
</div>''';
  }

  String get _html {
    final patrimonio = (ativo.numeroPatrimonio ?? '').trim();
    return [
      _etiqueta(
        nome: 'tipo',
        lado: 'acima',
        rotulo: 'Tipo',
        valor: StatusAtivo.rotuloTipo(ativo.tipo),
      ),
      _etiqueta(
        nome: 'status',
        lado: 'direita',
        rotulo: 'Status',
        valor: StatusAtivo.rotulo(ativo.status),
        corPonto: StatusAtivo.cor(ativo.status),
      ),
      _etiqueta(
        nome: 'patrimonio',
        lado: 'esquerda',
        rotulo: 'Patrimônio',
        valor: patrimonio.isEmpty ? 'Não informado' : patrimonio,
      ),
      _etiqueta(
        nome: 'sala',
        lado: 'abaixo',
        rotulo: 'Sala',
        valor: ativo.sala.trim().isEmpty ? '—' : ativo.sala,
      ),
      _gatilho,
    ].join('\n');
  }

  // Cores e medidas iguais às do app (AppColors / cards do painel).
  static const _css = '''
.etiqueta {
  position: relative;
  width: 10px; height: 10px;
  pointer-events: none;
  opacity: 0;
  transition: opacity .35s ease;
  font-family: Roboto, "Segoe UI", sans-serif;
}
.etiquetas-prontas .etiqueta { opacity: 1; }
.ponto {
  position: absolute; inset: 0;
  border-radius: 50%;
  background: #0D9488;
  border: 2px solid #FFFFFF;
  box-shadow: 0 0 0 4px rgba(13,148,136,.25);
}
.cartao {
  position: absolute;
  display: flex; flex-direction: column; gap: 1px;
  padding: 6px 10px;
  background: rgba(255,255,255,.96);
  border: 1px solid #E2E8F0;
  border-radius: 10px;
  box-shadow: 0 4px 12px rgba(15,23,42,.18);
  white-space: nowrap;
  transition: opacity .2s ease;
}
.cartao small {
  color: #475569; font-size: 9px; font-weight: 600;
  letter-spacing: .05em; text-transform: uppercase;
}
.cartao strong { color: #0F172A; font-size: 12px; font-weight: 700; }
.direita  .cartao { left: 18px;  top: 50%;  transform: translateY(-50%); }
.esquerda .cartao { right: 18px; top: 50%;  transform: translateY(-50%); }
.acima    .cartao { bottom: 18px; left: 50%; transform: translateX(-50%); }
.abaixo   .cartao { top: 18px;   left: 50%; transform: translateX(-50%); }
/* Ponto atrás do modelo: etiqueta mais apagada. */
.etiqueta:not([data-visible]) .cartao { opacity: .35; }
''';

  // Coloca cada etiqueta na caixa do modelo: tipo em cima, status à
  // direita, patrimônio à esquerda e sala embaixo, na frente. As laterais
  // ficam a 28% do centro, para o cartão não sair da tela.
  //
  // Roda pelo onerror de uma imagem invisível, e não por <script>: na web, o
  // pacote insere o HTML com innerHTML, que não executa <script> (no app
  // Android funciona dos dois jeitos). Por isso o código não usa aspas duplas
  // e age só no <model-viewer> em que está.
  static const _js =
      "(function(img){"
      "var mv=img.closest('model-viewer');"
      "if(!mv||mv.dataset.etiquetas)return;"
      "mv.dataset.etiquetas='1';"
      "var posicionar=function(){"
      "var c=mv.getBoundingBoxCenter(),d=mv.getDimensions();"
      "var pos={"
      "'hotspot-tipo':[c.x,c.y+d.y/2,c.z],"
      "'hotspot-status':[c.x+d.x*0.28,c.y+d.y*0.15,c.z],"
      "'hotspot-patrimonio':[c.x-d.x*0.28,c.y-d.y*0.15,c.z],"
      "'hotspot-sala':[c.x,c.y-d.y/2,c.z+d.z/2]};"
      "Object.keys(pos).forEach(function(n){var p=pos[n];"
      "mv.updateHotspot({name:n,position:p[0]+'m '+p[1]+'m '+p[2]+'m'});});"
      "mv.classList.add('etiquetas-prontas');};"
      "if(mv.loaded){posicionar();}else{mv.addEventListener('load',posicionar);}"
      "})(this)";

  static const _gatilho =
      '<img src="data:image/gif;base64,invalido" alt="" '
      'style="display:none" onerror="$_js">';

  @override
  Widget build(BuildContext context) {
    final tipo = StatusAtivo.rotuloTipo(ativo.tipo);

    return ModelViewer(
      // Recria o WebView quando muda o ativo (o HTML é montado uma vez só).
      key: ValueKey('modelo-${ativo.id}-$etiquetas'),
      id: 'modelo-ativo',
      // Na web, os assets são publicados em assets/<caminho>; no app,
      // o pacote lê o caminho do asset direto.
      src: kIsWeb
          ? 'assets/${Modelos3d.caminho(ativo.tipo)}'
          : Modelos3d.caminho(ativo.tipo),
      alt: 'Modelo 3D de $tipo',
      backgroundColor: fundo,
      cameraControls: true,
      disablePan: true,
      autoRotate: girarSozinho,
      autoRotateDelay: 1500,
      // Vista de três quartos, de cima: mostra frente, lateral e topo.
      cameraOrbit: '35deg 70deg auto',
      shadowIntensity: 1,
      interactionPrompt: InteractionPrompt.none,
      ar: false,
      debugLogging: false,
      innerModelViewerHtml: etiquetas ? _html : null,
      relatedCss: etiquetas ? _css : null,
    );
  }
}
