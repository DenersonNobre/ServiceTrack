// Interface visual de Preview do Laudo Técnico (UC-05.02 / UC-05.03).
//
// SRP: Renderizar resumo executivo do laudo, status de compilação, ilustração e botões
// de ação com alvos táteis mínimos de 48dp x 48dp e cores canônicas (Deep Petrol Green #115E59).

import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import 'package:service_track/core/ui/.index.dart';

import 'report_preview_controller.dart';

/// Tela de pré-visualização e envio com 1 toque do Laudo Técnico.
final class ReportPreviewPage extends IKortexPage<ReportPreviewController> {
  const ReportPreviewPage({super.key});

  @override
  Widget buildPage(BuildContext context) {
    final controller = this.controller;
    controller.ensureInitialized();

    return Scaffold(
      backgroundColor: context.serviceTrackColors.surface,
      appBar: AppBar(
        title: const Text('Laudo Técnico'),
        backgroundColor: context.serviceTrackColors.surface,
        foregroundColor: context.serviceTrackColors.gray900,
        elevation: 0,
      ),
      body: SafeArea(
        child: KortexWatch(
          builder: (context, _) {
            if (controller.loading.value) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      color: context.serviceTrackColors.primaryAction,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Gerando Laudo PDF executivo...',
                      style: TextStyle(
                        fontSize: 14,
                        color: context.serviceTrackColors.gray700,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (controller.errorMessage.value != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: context.serviceTrackColors.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.errorMessage.value!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: context.serviceTrackColors.gray900,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ConstrainedBox(
                        constraints: kMinTouchTargetConstraints,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                context.serviceTrackColors.primaryAction,
                            foregroundColor: Colors.white,
                            minimumSize: kMinTouchTargetSize,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: controller.generate,
                          icon: const Icon(Icons.refresh, size: 20),
                          label: const Text('Tentar Novamente'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final data = controller.reportData;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Ilustração ou Ícone de Laudo Pronto
                  Center(
                    child: Image.asset(
                      'assets/images/report_pdf_ready.png',
                      width: 140,
                      height: 140,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: context.serviceTrackColors.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.picture_as_pdf,
                          size: 48,
                          color: context.serviceTrackColors.primaryAction,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Resumo Executivo em Card
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: context.serviceTrackColors.border,
                      ),
                    ),
                    color: context.serviceTrackColors.surfaceCard,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'OS #${data.workOrderId}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      context.serviceTrackColors.primaryAction,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: context.serviceTrackColors.successBg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: context
                                        .serviceTrackColors
                                        .successBorder,
                                  ),
                                ),
                                child: Text(
                                  data.status,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        context.serviceTrackColors.successText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          if (data.customerName != null) ...[
                            _buildInfoRow(
                              context,
                              'Cliente',
                              data.customerName!,
                            ),
                            const SizedBox(height: 8),
                          ],
                          _buildInfoRow(
                            context,
                            'Data Agendada',
                            data.scheduledDateFormatted,
                          ),
                          if (data.completedDateFormatted != null) ...[
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              context,
                              'Conclusão',
                              data.completedDateFormatted!,
                            ),
                          ],
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            context,
                            'Serviço',
                            data.serviceDescription,
                          ),
                          if (data.estimatedAmountFormatted != null) ...[
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              context,
                              'Valor',
                              data.estimatedAmountFormatted!,
                            ),
                          ],
                          if (data.checklistItems.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              context,
                              'Checklist',
                              '${data.checklistItems.length} itens verificados',
                            ),
                          ],
                          if (data.photos.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              context,
                              'Evidências',
                              '${data.photos.length} fotos anexadas',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Botão CTA de Compartilhamento Nativo com 1 Toque (UC-05.03)
                  ConstrainedBox(
                    constraints: kMinTouchTargetConstraints,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            context.serviceTrackColors.primaryAction,
                        foregroundColor: Colors.white,
                        minimumSize: kMinTouchTargetSize,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: controller.sharing.value
                          ? null
                          : controller.share,
                      icon: controller.sharing.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.share, size: 20),
                      label: Text(
                        controller.sharing.value
                            ? 'Preparando Envio...'
                            : 'Compartilhar Laudo PDF',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: context.serviceTrackColors.gray500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.serviceTrackColors.gray900,
            ),
          ),
        ),
      ],
    );
  }
}
