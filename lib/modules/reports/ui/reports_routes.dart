// Bindings de rotas escopadas do módulo de Relatórios e Laudos PDF (UC-05.02 / UC-05.03).
//
// SRP: Definir rotas com injeção escopada Kortex para laudos técnicos.

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kortex/kortex.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/security/document_at_rest_cipher_port.dart';
import '../../../core/ui/app_scoped_route.dart';
import '../../checklists/data/checklist_answer_sqlite_repository.dart';
import '../../checklists/data/checklist_template_sqlite_repository.dart';
import '../../checklists/domain/entities/checklist_answer.dart';
import '../../checklists/domain/entities/checklist_template.dart';
import '../../customers/data/customer_sqlite_repository.dart';
import '../../profile/data/file_technician_profile_repository.dart';
import '../../work_orders/data/work_order_sqlite_repository.dart';
import '../../work_orders/domain/value_objects/work_order_status.dart';
import '../data/pdf_report_generator_adapter.dart';
import '../data/report_data_assembler.dart';
import '../data/report_storage_adapter.dart';
import '../data/share_service_adapter.dart';
import '../domain/models/report_data.dart';
import '../domain/models/report_history_item.dart';
import '../domain/ports/pdf_report_generator_port.dart';
import '../domain/ports/report_failure_codes.dart';
import '../domain/ports/report_storage_port.dart';
import '../domain/ports/share_service_port.dart';
import 'history/report_history_controller.dart';
import 'history/report_history_page.dart';
import 'preview/report_preview_controller.dart';
import 'preview/report_preview_page.dart';

/// Bindings de rotas do módulo de relatórios.
final class ReportsRoutes {
  const ReportsRoutes({
    required this.pdfGenerator,
    required this.shareService,
    this.reportStorage,
    this.reportDataLoader,
    this.reportHistoryLoader,
    this.tempPathResolver,
    this.fileSaver,
  });

  factory ReportsRoutes.fromDatabase({
    required SqliteProvider database,
    IDocumentAtRestCipher? documentCipher,
  }) => ReportsRoutes(
    pdfGenerator: const PdfReportGeneratorAdapter(),
    shareService: const ShareServiceAdapter(),
    reportStorage: ReportStorageAdapter(),
    reportDataLoader: (id) => _loadReportData(database, documentCipher, id),
    reportHistoryLoader: () => _loadReportHistory(database, documentCipher),
  );

  final IPdfReportGeneratorPort pdfGenerator;
  final IShareServicePort shareService;
  final IReportStoragePort? reportStorage;
  final ReportDataLoader? reportDataLoader;
  final ReportHistoryLoader? reportHistoryLoader;
  final TempPathResolver? tempPathResolver;
  final FileSaver? fileSaver;

  /// Rota escopada para histórico visual de laudos concluídos (UC-05.04).
  Route<void> history({
    ReportHistoryLoader? loadHistory,
    required void Function(String workOrderId) onOpenReport,
  }) {
    final loader = loadHistory ?? reportHistoryLoader;
    if (loader == null) {
      throw ArgumentError(
        'ReportsRoutes.history requer um loader de histórico.',
      );
    }
    return appScopedRoute<ReportHistoryController, void>(
      create: (_) => ReportHistoryController(loadHistory: loader),
      builder: (_, _) => ReportHistoryPage(onOpenReport: onOpenReport),
    );
  }

  /// Rota escopada para pré-visualização e envio do laudo PDF.
  ///
  /// Aceita [ReportData] diretamente (compatibilidade) ou [String] com o id da OS
  /// quando [reportDataLoader] estiver configurado.
  Route<void> preview([Object? data]) {
    final resolved = data;
    if (resolved is ReportData) {
      return appScopedRoute<ReportPreviewController, void>(
        create: (_) => ReportPreviewController(
          reportData: resolved,
          pdfGenerator: pdfGenerator,
          shareService: shareService,
          reportStorage: reportStorage,
          tempPathResolver: tempPathResolver,
          fileSaver: fileSaver,
        ),
        builder: (context, _) => const ReportPreviewPage(),
      );
    }

    if (resolved is String) {
      final loader = reportDataLoader;
      if (loader == null) {
        throw ArgumentError(
          'ReportsRoutes.reportDataLoader é obrigatório para abrir por workOrderId.',
        );
      }
      return appScopedRoute<ReportPreviewController, void>(
        create: (_) => ReportPreviewController(
          workOrderId: resolved,
          reportDataLoader: loader,
          pdfGenerator: pdfGenerator,
          shareService: shareService,
          reportStorage: reportStorage,
          tempPathResolver: tempPathResolver,
          fileSaver: fileSaver,
        ),
        builder: (context, _) => const ReportPreviewPage(),
      );
    }

    throw ArgumentError(
      'ReportsRoutes.preview espera ReportData ou String workOrderId, recebeu: ${resolved.runtimeType}.',
    );
  }

  static Future<IResult<ReportData, ValidationError>> _loadReportData(
    SqliteProvider database,
    IDocumentAtRestCipher? documentCipher,
    String workOrderId,
  ) async {
    try {
      final workOrders = WorkOrderSqliteRepository(
        provider: database,
        documentCipher: documentCipher,
      );
      final customers = CustomerSqliteRepository(provider: database);
      final templates = ChecklistTemplateSqliteRepository(provider: database);
      final answers = ChecklistAnswerSqliteRepository(provider: database);
      final profiles = FileTechnicianProfileRepository(
        baseDir: getApplicationSupportDirectory,
      );

      final workOrdersResult = await workOrders.findAll();
      if (workOrdersResult.isFailure) {
        final error = workOrdersResult.getOrNullFailure()!;
        return Failure(
          ValidationError(
            code: error.code,
            message: 'Não foi possível carregar a Ordem de Serviço.',
          ),
        );
      }
      final workOrder = workOrdersResult
          .getOrNull()!
          .where((item) => item.id == workOrderId)
          .firstOrNull;
      if (workOrder == null) {
        return const Failure(
          ValidationError(
            code: ReportFailureCodes.workOrderNotFound,
            message: 'Ordem de Serviço não encontrada para gerar o laudo.',
          ),
        );
      }

      final customerResult = await customers.findById(workOrder.customerId);
      final profileResult = await profiles.load();
      final customer = customerResult.isSuccess
          ? customerResult.getOrNull()
          : null;
      final profile = profileResult.isSuccess
          ? profileResult.getOrNull()
          : null;

      Uint8List? logoBytes;
      final logoPath = profile?.logoPath;
      if (logoPath != null && logoPath.isNotEmpty) {
        final logo = File(logoPath);
        if (await logo.exists()) {
          logoBytes = await logo.readAsBytes();
        }
      }

      ChecklistTemplate? template;
      final templateId = workOrder.checklistTemplateId;
      if (templateId != null && templateId.isNotEmpty) {
        final result = await templates.findById(templateId);
        if (result.isSuccess) template = result.getOrNull();
      }

      var reportAnswers = const <ChecklistAnswer>[];
      final answersResult = await answers.findByWorkOrder(workOrderId);
      if (answersResult.isSuccess) reportAnswers = answersResult.getOrNull()!;

      return Success(
        ReportDataAssembler.assemble(
          workOrder: workOrder,
          customer: customer,
          technicianProfile: profile,
          template: template,
          answers: reportAnswers,
          technicianLogoBytes: logoBytes,
        ),
      );
    } catch (_) {
      return const Failure(
        ValidationError(
          code: ReportFailureCodes.reportDataLoadFailed,
          message: 'Não foi possível carregar os dados do laudo.',
        ),
      );
    }
  }

  static Future<IResult<List<ReportHistoryItem>, ValidationError>>
  _loadReportHistory(
    SqliteProvider database,
    IDocumentAtRestCipher? documentCipher,
  ) async {
    try {
      final workOrders = WorkOrderSqliteRepository(
        provider: database,
        documentCipher: documentCipher,
      );
      final customers = CustomerSqliteRepository(provider: database);
      final workOrdersResult = await workOrders.findAll();
      if (workOrdersResult.isFailure) {
        final error = workOrdersResult.getOrNullFailure()!;
        return Failure(
          ValidationError(
            code: error.code,
            message: 'Não foi possível carregar o histórico de laudos.',
          ),
        );
      }

      final customersResult = await customers.findAll();
      final customersById = <String, String>{};
      if (customersResult.isSuccess) {
        for (final customer in customersResult.getOrNull()!) {
          customersById[customer.id] = customer.name.value;
        }
      }

      final completed =
          workOrdersResult
              .getOrNull()!
              .where((item) => item.status == WorkOrderStatus.completed)
              .toList()
            ..sort(
              (left, right) => right.scheduledAt.compareTo(left.scheduledAt),
            );
      final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
      return Success(
        completed
            .map(
              (workOrder) => ReportHistoryItem(
                workOrderId: workOrder.id,
                serviceDescription: workOrder.serviceDescription,
                scheduledDateFormatted: dateFormat.format(
                  workOrder.scheduledAt.toLocal(),
                ),
                completedDateFormatted: workOrder.checkOut == null
                    ? null
                    : dateFormat.format(
                        workOrder.checkOut!.timestampUtc.toLocal(),
                      ),
                customerName: customersById[workOrder.customerId],
                status: workOrder.status.code,
              ),
            )
            .toList(growable: false),
      );
    } catch (_) {
      return const Failure(
        ValidationError(
          code: ReportFailureCodes.reportHistoryLoadFailed,
          message: 'Não foi possível carregar o histórico de laudos.',
        ),
      );
    }
  }
}
