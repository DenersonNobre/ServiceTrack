// Tela de bloqueio/desbloqueio (UC-01.02).
//
// SRP: renderiza o gate de desbloqueio (biometria automática + PIN manual)
// e delega decisões ao LockController. Não contém regra de negócio.
//
// Pattern: IKortexPage + KortexWatch.

import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import 'package:service_track/core/ui/.index.dart';

import 'lock_controller.dart';
import 'widgets/pin_keypad.dart';

/// Página de bloqueio com biometria e PIN manual.
final class LockPage extends IKortexPage<LockController> {
  /// Cria a página de bloqueio.
  const LockPage({super.key});

  @override
  Widget buildPage(BuildContext context) {
    final controller = this.controller;
    controller.ensureInitialized();
    return Scaffold(
      backgroundColor: context.serviceTrackColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: KortexWatch(
                builder: (context, _) {
                  if (controller.checkingBiometric.value &&
                      !controller.showPin.value) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          color: context.serviceTrackColors.primaryAction,
                        ),
                        const SizedBox(height: 16),
                        const Text('Verificando identidade...'),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Image.asset(
                          'assets/images/lock_security.png',
                          width: 120,
                          height: 120,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'App bloqueado',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: context.serviceTrackColors.gray900,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Digite seu PIN para continuar.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.serviceTrackColors.gray700,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text('Digite seu PIN'),
                      const SizedBox(height: 12),
                      _PinDots(length: controller.pin.value.length),
                      if (controller.pinError.value != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          controller.pinError.value!,
                          style: TextStyle(
                            color: context.serviceTrackColors.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (controller.submittingPin.value)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: CircularProgressIndicator(
                              color: context.serviceTrackColors.primaryAction,
                            ),
                          ),
                        )
                      else
                        PinKeypad(
                          onDigit: controller.appendDigit,
                          onBackspace: controller.backspace,
                          onSubmit: controller.submitPin,
                        ),
                      const SizedBox(height: 8),
                      if (controller.canUseBiometrics.value)
                        CheckboxListTile(
                          key: const Key('lock-toggle-biometrics'),
                          value: controller.biometricsEnabled.value,
                          activeColor: context.serviceTrackColors.primaryAction,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('Ativar biometria'),
                          onChanged: controller.submittingPin.value
                              ? null
                              : (v) => controller.toggleBiometrics(v ?? false),
                        )
                      else
                        CheckboxListTile(
                          key: const Key('lock-toggle-remember-me'),
                          value: controller.rememberMeEnabled.value,
                          activeColor: context.serviceTrackColors.primaryAction,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('Lembrar de mim'),
                          onChanged: controller.submittingPin.value
                              ? null
                              : (v) => controller.toggleRememberMe(v ?? false),
                        ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.center,
                        child: TextButton(
                          key: const Key('lock-forgot-pin'),
                          style: TextButton.styleFrom(
                            minimumSize: kMinTouchTargetSize,
                            foregroundColor:
                                context.serviceTrackColors.primaryAction,
                          ),
                          onPressed: controller.forgotPin,
                          child: const Text('Esqueci meu PIN / senha'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinDots extends StatelessWidget {
  const _PinDots({required this.length});
  final int length;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const Key('lock-pin-dots'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (i) {
        final filled = i < length;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: filled
                ? context.serviceTrackColors.primaryAction
                : Colors.transparent,
            border: Border.all(
              color: context.serviceTrackColors.primaryAction,
              width: 1.5,
            ),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}
