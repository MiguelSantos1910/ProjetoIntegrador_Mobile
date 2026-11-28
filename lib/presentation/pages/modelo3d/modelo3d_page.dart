import 'package:flutter/material.dart';

import 'package:mobile_integrador/data/models/ativo.dart';
import 'package:mobile_integrador/presentation/widgets/shared/appColors/app_colors.dart';
import 'package:mobile_integrador/presentation/widgets/shared/modelo3d/modelo_ativo_3d.dart';
import 'package:mobile_integrador/presentation/widgets/shared/statusBadge/status_badge.dart';

/// Modelo 3D do ativo, aberto a partir da leitura do QR Code.
///
/// Há um modelo por tipo de ativo, embutido no app em
/// `lib/assets/modelos3d/<tipo>.glb` (gabinete, monitor, teclado, mesa).
/// Para trocar um modelo, basta substituir o arquivo com o mesmo nome.
class Modelo3dPage extends StatefulWidget {
  final Ativo ativo;

  const Modelo3dPage({super.key, required this.ativo});

  @override
  State<Modelo3dPage> createState() => _Modelo3dPageState();
}

class _Modelo3dPageState extends State<Modelo3dPage> {
  /// null = verificando; true/false = o arquivo existe ou não no app.
  bool? _modeloDisponivel;

  @override
  void initState() {
    super.initState();
    _verificarModelo();
  }

  // Sem o arquivo, o visualizador ficaria em branco: mostramos um aviso.
  Future<void> _verificarModelo() async {
    final existe = await Modelos3d.disponivel(widget.ativo.tipo);
    if (mounted) setState(() => _modeloDisponivel = existe);
  }

  @override
  Widget build(BuildContext context) {
    final ativo = widget.ativo;
    final tipo = StatusAtivo.rotuloTipo(ativo.tipo);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Modelo 3D',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ativo.descricao.isEmpty ? tipo : ativo.descricao,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                [
                  tipo,
                  if ((ativo.numeroPatrimonio ?? '').isNotEmpty)
                    'Patrimônio ${ativo.numeroPatrimonio}',
                  'Sala ${ativo.sala}',
                ].join(' · '),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundCards,
                    border: Border.all(color: AppColors.borderColor),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _buildVisualizador(tipo),
                ),
              ),
              if (_modeloDisponivel == true) ...[
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.touch_app_outlined,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Arraste para girar · pinça para zoom',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisualizador(String tipo) {
    switch (_modeloDisponivel) {
      case null:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.mainColor),
        );

      case false:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.view_in_ar_outlined,
                    color: AppColors.warning,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Modelo 3D de $tipo indisponível',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Este tipo de ativo ainda não tem um modelo cadastrado no app.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );

      case true:
        return ModeloAtivo3d(
          ativo: widget.ativo,
          fundo: AppColors.backgroundCards,
          girarSozinho: true,
        );
    }
  }
}
