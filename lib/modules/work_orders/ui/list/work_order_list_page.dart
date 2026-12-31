// Lista de Ordens de Serviço (UC-03.01 base, UC-03.02 filtros, UC-03.03 check-in).
//
// SRP: renderizar lista de OS, filtros e ações de check-in. Não contém regra de negócio.

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:kortex/kortex.dart';
import 'package:signature/signature.dart';

import 'package:service_track/core/ui/.index.dart';

import '../../../../core/.index.dart';
import '../../domain/ports/work_order_failure_codes.dart';
import '../../domain/value_objects/check_in_bypass_reason.dart';
import '../../domain/value_objects/digital_signature.dart';
import '../../domain/value_objects/document_protection.dart';
import '../../domain/value_objects/work_order_status.dart';
import 'work_order_list_controller.dart';

final class WorkOrderListPage extends IKortexPage<WorkOrderListController> {
  const WorkOrderListPage({
    super.key,
    this.onAdd,
    this.onChecklist,
    this.onTemplates,
    this.onReport,
  });
  final VoidCallback? onAdd;
  final void Function(String workOrderId, String templateId)? onChecklist;

  /// Abre o cadastro/listagem de modelos de checklist (UC-04.09).
  final VoidCallback? onTemplates;

  /// Visualiza o laudo técnico da OS concluída (UC-05.04).
  final void Function(String workOrderId)? onReport;

  @override
  Widget buildPage(BuildContext context) {
    final controller = this.controller;
    controller.ensureLoaded();
    return Scaffold(
      backgroundColor: context.serviceTrackColors.surface,
      appBar: AppBar(
        backgroundColor: context.serviceTrackColors.surface,
        title: const Text('Ordens de Serviço'),
        actions: [
          if (onTemplates != null)
            IconButton(
              key: const Key('wo-templates'),
              tooltip: 'Modelos de checklist',
              constraints: kMinTouchTargetConstraints,
              icon: const Icon(Icons.checklist_outlined),
              onPressed: onTemplates,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('wo-add'),
        backgroundColor: context.serviceTrackColors.primaryAction,
        foregroundColor: Colors.white,
        onPressed: onAdd,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: KortexWatch(
          builder: (context, _) {
            if (controller.loading.value) {
              return Center(
                child: CircularProgressIndicator(
                  color: context.serviceTrackColors.primaryAction,
                ),
              );
            }
            if (controller.error.value != null) {
              return Center(child: Text(controller.error.value!));
            }
            final items = controller.filteredItems;
            final startingId = controller.startingId.value;
            final completingId = controller.completingId.value;
            return Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      for (final f in WorkOrderListFilter.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: ChoiceChip(
                              key: Key('wo-filter-${f.name}'),
                              label: Text(_filterLabel(f)),
                              selected: controller.filter.value == f,
                              onSelected: (_) => controller.filter.value = f,
                              selectedColor:
                                  context.serviceTrackColors.primaryAction,
                              labelStyle: TextStyle(
                                color: controller.filter.value == f
                                    ? Colors.white
                                    : context.serviceTrackColors.gray700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: items.isEmpty
                      ? const AppEmptyState(
                          icon: Icons.assignment_outlined,
                          imageAsset: 'assets/images/empty_work_orders.png',
                          title: 'Nenhuma OS encontrada.',
                          message:
                              'Crie uma nova ordem de serviço pelo botão +.',
                        )
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, i) {
                            final wo = items[i];
                            final isBusy =
                                startingId == wo.id || completingId == wo.id;
                            return ListTile(
                              key: Key('wo-${wo.id}'),
                              title: Text(wo.serviceDescription),
                              subtitle: Text(
                                '${wo.status.code} • ${wo.scheduledAt.toLocal().toString().substring(0, 16)}',
                              ),
                              minTileHeight: 56,
                              trailing:
                                  (wo.status == WorkOrderStatus.scheduled ||
                                      wo.status == WorkOrderStatus.inProgress ||
                                      wo.status == WorkOrderStatus.paused ||
                                      wo.status == WorkOrderStatus.completed)
                                  ? isBusy
                                        ? const SizedBox(
                                            width: 48,
                                            height: 48,
                                            child: Padding(
                                              padding: EdgeInsets.all(12),
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          )
                                        : PopupMenuButton<String>(
                                            key: Key('wo-actions-${wo.id}'),
                                            icon: const Icon(Icons.more_vert),
                                            tooltip: 'Ações',
                                            onSelected: (v) {
                                              if (v == 'start') {
                                                _startService(
                                                  context,
                                                  controller,
                                                  wo.id,
                                                );
                                              }
                                              if (v == 'pause') {
                                                _pauseWorkOrder(
                                                  context,
                                                  controller,
                                                  wo.id,
                                                );
                                              }
                                              if (v == 'resume') {
                                                _resumeWorkOrder(
                                                  context,
                                                  controller,
                                                  wo.id,
                                                );
                                              }
                                              if (v == 'complete') {
                                                _completeWorkOrder(
                                                  context,
                                                  controller,
                                                  wo.id,
                                                );
                                              }
                                              if (v == 'cancel') {
                                                _cancelWorkOrder(
                                                  context,
                                                  controller,
                                                  wo.id,
                                                );
                                              }
                                              if (v == 'checklist') {
                                                final tpl =
                                                    wo.checklistTemplateId;
                                                if (tpl != null) {
                                                  onChecklist?.call(wo.id, tpl);
                                                }
                                              }
                                              if (v == 'report') {
                                                onReport?.call(wo.id);
                                              }
                                            },
                                            itemBuilder: (_) => [
                                              if (wo.status ==
                                                  WorkOrderStatus.scheduled)
                                                const PopupMenuItem(
                                                  value: 'start',
                                                  child: Text(
                                                    'Iniciar atendimento',
                                                  ),
                                                ),
                                              if (wo.status ==
                                                  WorkOrderStatus
                                                      .inProgress) ...[
                                                if (wo.checklistTemplateId !=
                                                    null)
                                                  const PopupMenuItem(
                                                    value: 'checklist',
                                                    child: Text('Checklist'),
                                                  ),
                                                const PopupMenuItem(
                                                  value: 'pause',
                                                  child: Text('Pausar OS'),
                                                ),
                                                const PopupMenuItem(
                                                  value: 'complete',
                                                  child: Text('Concluir OS'),
                                                ),
                                              ],
                                              if (wo.status ==
                                                  WorkOrderStatus.paused)
                                                const PopupMenuItem(
                                                  value: 'resume',
                                                  child: Text(
                                                    'Retomar atendimento',
                                                  ),
                                                ),
                                              if (wo.status ==
                                                  WorkOrderStatus.completed)
                                                PopupMenuItem(
                                                  key: Key(
                                                    'wo-action-report-${wo.id}',
                                                  ),
                                                  value: 'report',
                                                  child: const Text(
                                                    'Visualizar Laudo',
                                                  ),
                                                ),
                                              if (wo.status !=
                                                      WorkOrderStatus
                                                          .completed &&
                                                  wo.status !=
                                                      WorkOrderStatus.cancelled)
                                                const PopupMenuItem(
                                                  value: 'cancel',
                                                  child: Text('Cancelar OS'),
                                                ),
                                            ],
                                          )
                                  : null,
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _startService(
    BuildContext context,
    WorkOrderListController controller,
    String workOrderId,
  ) async {
    final result = await controller.startService(workOrderId);
    if (!context.mounted) return;
    if (result.isSuccess) return;
    final err = result.getOrNullFailure()!;
    final reason = _bypassReasonForCode(err.code);
    if (reason == null) {
      AppFeedback.showError(context, err.message);
      return;
    }
    final bypassed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Localização indisponível'),
        content: Text(
          '${err.message}\n\nDeseja registrar o check-in sem GPS? '
          'Este bypass será auditado com motivo explícito.',
        ),
        actions: [
          if (err.code ==
                  WorkOrderFailureCodes.locationPermissionDeniedForever ||
              err.code == WorkOrderFailureCodes.locationServiceDisabled)
            TextButton(
              onPressed: () async {
                if (err.code ==
                    WorkOrderFailureCodes.locationPermissionDeniedForever) {
                  await Geolocator.openAppSettings();
                } else {
                  await Geolocator.openLocationSettings();
                }
              },
              child: const Text('Abrir configurações'),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('wo-bypass-confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: context.serviceTrackColors.primaryAction,
            ),
            child: const Text('Registrar bypass'),
          ),
        ],
      ),
    );
    if (bypassed != true || !context.mounted) return;
    final bypassResult = await controller.startServiceWithBypass(
      workOrderId,
      reason,
    );
    if (!context.mounted) return;
    if (bypassResult.isFailure) {
      AppFeedback.showError(context, bypassResult.getOrNullFailure()!.message);
    }
  }

  Future<void> _completeWorkOrder(
    BuildContext context,
    WorkOrderListController controller,
    String workOrderId,
  ) async {
    final policyResult = await controller.loadPolicy();
    if (!context.mounted) return;
    if (policyResult.isFailure) {
      AppFeedback.showError(context, policyResult.getOrNullFailure()!.message);
      return;
    }
    final requireDoc = policyResult.getOrNull()!.requireReceiverDocument;
    if (requireDoc && !controller.documentAtRestProtectionAvailable) {
      AppFeedback.showError(context, kDocumentProtectionUnavailableMessage);
      return;
    }
    final nameController = TextEditingController();
    final docController = TextEditingController();
    final sigController = SignatureController(
      penStrokeWidth: 2,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Concluir OS'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('wo-complete-name'),
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do recebedor',
                    hintText: 'Informe o nome de quem recebeu',
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                if (requireDoc) ...[
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('wo-complete-doc'),
                    controller: docController,
                    decoration: const InputDecoration(
                      labelText: 'Documento do recebedor (CPF/RG)',
                      hintText: 'Informe o documento',
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  'A conclusão exige checklist válido conforme política (INV-03/D-05).',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.serviceTrackColors.gray500,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Assinatura do recebedor',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: context.serviceTrackColors.border,
                    ),
                  ),
                  child: Signature(
                    controller: sigController,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: sigController.clear,
                    style: TextButton.styleFrom(
                      minimumSize: kMinTouchTargetSize,
                    ),
                    child: const Text('Limpar assinatura'),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(minimumSize: kMinTouchTargetSize),
            child: const Text('Voltar'),
          ),
          FilledButton(
            key: const Key('wo-complete-confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: context.serviceTrackColors.primaryAction,
              minimumSize: kMinTouchTargetSize,
            ),
            child: const Text('Concluir OS'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      nameController.dispose();
      docController.dispose();
      sigController.dispose();
      return;
    }
    final name = nameController.text;
    final doc = docController.text;
    final pngBytes = sigController.isEmpty
        ? null
        : await sigController.toPngBytes();
    nameController.dispose();
    docController.dispose();
    sigController.dispose();
    if (!context.mounted) return;
    if (pngBytes == null) {
      AppFeedback.showError(context, 'Informe a assinatura do recebedor.');
      return;
    }
    final sigResult = DigitalSignature.tryCreate(
      signatureBytes: pngBytes,
      signerName: name,
      documentNumber: doc.isEmpty ? null : doc,
      requireDocumentByPolicy: requireDoc,
    );
    if (sigResult.isFailure) {
      AppFeedback.showError(context, sigResult.getOrNullFailure()!.message);
      return;
    }
    final result = await controller.completeWorkOrder(
      workOrderId,
      signature: sigResult.getOrNull()!,
    );
    if (!context.mounted) return;
    if (result.isFailure) {
      AppFeedback.showError(context, result.getOrNullFailure()!.message);
      return;
    }

    if (onReport != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Ordem de Serviço concluída com sucesso!'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Ver Laudo',
            textColor: Colors.white,
            onPressed: () => onReport?.call(workOrderId),
          ),
        ),
      );
    }
  }

  Future<void> _pauseWorkOrder(
    BuildContext context,
    WorkOrderListController controller,
    String workOrderId,
  ) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pausar OS'),
        content: TextField(
          key: const Key('wo-pause-reason'),
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Justificativa',
            hintText: 'Informe o motivo da pausa',
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(minimumSize: kMinTouchTargetSize),
            child: const Text('Voltar'),
          ),
          FilledButton(
            key: const Key('wo-pause-confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: context.serviceTrackColors.primaryAction,
              minimumSize: kMinTouchTargetSize,
            ),
            child: const Text('Pausar OS'),
          ),
        ],
      ),
    );
    final reason = reasonController.text;
    reasonController.dispose();
    if (confirmed != true || !context.mounted) return;
    final result = await controller.pause(workOrderId, reason);
    if (!context.mounted) return;
    if (result.isFailure) {
      AppFeedback.showError(context, result.getOrNullFailure()!.message);
    }
  }

  Future<void> _resumeWorkOrder(
    BuildContext context,
    WorkOrderListController controller,
    String workOrderId,
  ) async {
    final result = await controller.resume(workOrderId);
    if (!context.mounted) return;
    if (result.isFailure) {
      AppFeedback.showError(context, result.getOrNullFailure()!.message);
    }
  }

  Future<void> _cancelWorkOrder(
    BuildContext context,
    WorkOrderListController controller,
    String workOrderId,
  ) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar OS'),
        content: TextField(
          key: const Key('wo-cancel-reason'),
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Justificativa',
            hintText: 'Informe o motivo do cancelamento',
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(minimumSize: kMinTouchTargetSize),
            child: const Text('Voltar'),
          ),
          FilledButton(
            key: const Key('wo-cancel-confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: context.serviceTrackColors.error,
              minimumSize: kMinTouchTargetSize,
            ),
            child: const Text('Cancelar OS'),
          ),
        ],
      ),
    );
    final reason = reasonController.text;
    reasonController.dispose();
    if (confirmed != true || !context.mounted) return;
    final result = await controller.cancel(workOrderId, reason);
    if (!context.mounted) return;
    if (result.isFailure) {
      AppFeedback.showError(context, result.getOrNullFailure()!.message);
    }
  }

  CheckInBypassReason? _bypassReasonForCode(String code) => switch (code) {
    WorkOrderFailureCodes.locationPermissionDenied =>
      CheckInBypassReason.permissionDenied,
    WorkOrderFailureCodes.locationPermissionDeniedForever =>
      CheckInBypassReason.permissionDeniedPermanently,
    WorkOrderFailureCodes.locationServiceDisabled =>
      CheckInBypassReason.gpsUnavailable,
    WorkOrderFailureCodes.locationTimeout => CheckInBypassReason.timeout,
    WorkOrderFailureCodes.locationUnavailable =>
      CheckInBypassReason.gpsUnavailable,
    WorkOrderFailureCodes.locationInvalidData =>
      CheckInBypassReason.gpsUnavailable,
    _ => null,
  };

  String _filterLabel(WorkOrderListFilter f) => switch (f) {
    WorkOrderListFilter.all => 'Todas',
    WorkOrderListFilter.today => 'Hoje',
    WorkOrderListFilter.scheduled => 'Agendadas',
    WorkOrderListFilter.inProgress => 'Em Andamento',
    WorkOrderListFilter.paused => 'Pausadas',
    WorkOrderListFilter.completed => 'Concluídas',
  };
}
