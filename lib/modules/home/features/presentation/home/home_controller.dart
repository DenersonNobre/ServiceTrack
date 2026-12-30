import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kortex/kortex.dart';

import '../../../domain/models/home_data.dart';
import 'home_usecases.dart';

/// Reactive controller for the operational home summary.
final class HomeController extends IKortexController {
  HomeController({required this.useCases});

  final HomeUseCases useCases;
  final KortexSignal<bool> loading = KortexSignal<bool>(true);
  final KortexSignal<String?> error = KortexSignal<String?>(null);
  final KortexSignal<HomeData> data = KortexSignal<HomeData>(HomeData.empty);

  bool _loaded = false;
  bool _isDisposed = false;

  @override
  bool get isDisposed => _isDisposed;

  /// Loads the summary once when the page first appears.
  void ensureLoaded() {
    if (_isDisposed || _loaded) return;
    _loaded = true;
    // ignore: discarded_futures
    load();
  }

  /// Reloads KPIs and upcoming visits from local storage.
  Future<void> load() async {
    if (_isDisposed) return;
    loading.value = true;
    error.value = null;
    try {
      final result = await useCases
          .load(DateTime.now())
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () => const Failure(
              ValidationError(
                code: 'timeout',
                message: 'Tempo limite excedido ao carregar ordens de serviço (timeout de 5s)',
              ),
            ),
          );
      if (_isDisposed) return;
      switch (result) {
        case Success(:final value):
          data.value = value;
        case Failure(value: final failure):
          error.value = failure.message;
      }
    } on TimeoutException catch (error) {
      debugPrint('[HomeController] load timeout: $error');
      if (_isDisposed) return;
      this.error.value = 'Tempo limite excedido ao carregar dados';
    } catch (error, stack) {
      debugPrint('[HomeController] load failed: $error\n$stack');
      if (_isDisposed) return;
      this.error.value = 'Falha ao carregar dados: $error';
    } finally {
      if (!_isDisposed) loading.value = false;
    }
  }

  @override
  void onDispose() {
    _isDisposed = true;
    loading.dispose();
    error.dispose();
    data.dispose();
  }
}
