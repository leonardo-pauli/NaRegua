import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';

class PhoneVerificationModal extends StatefulWidget {
  final String phoneNumber;
  final void Function(String verificationId, String smsCode) onVerified;

  const PhoneVerificationModal({
    super.key,
    required this.phoneNumber,
    required this.onVerified,
  });

  @override
  State<PhoneVerificationModal> createState() => _PhoneVerificationModalState();
}

class _PhoneVerificationModalState extends State<PhoneVerificationModal> {
  final _otpController = TextEditingController();
  String? _verificationId;
  String? _localError;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _onConfirm() {
    final code = _otpController.text.trim();
    if (code.length < 6 || _verificationId == null) {
      setState(() {
        _localError = 'Digite o código de 6 dígitos recebido';
      });
      return;
    }
    widget.onVerified(_verificationId!, code);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<AuthBloc>()
            ..add(SignInWithPhoneEvent(phoneNumber: widget.phoneNumber)),
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthOtpSent) {
            setState(() {
              _verificationId = state.verificationId;
              _localError = null;
            });
          }
        },
        builder: (context, state) {
          final palette = context.palette;
          final isSending = state is AuthLoading || state is AuthInitial;
          final errorMessage =
              _localError ?? (state is AuthError ? state.message : null);

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            backgroundColor: palette.surface,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context, palette),
                  const SizedBox(height: 16),
                  Text(
                    'Enviamos um código de verificação para:',
                    style: TextStyle(
                      fontSize: 14,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.phoneNumber,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (isSending) ...[
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(
                          color: AppColors.primaryOrange,
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        'Enviando código por SMS...',
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ] else ...[
                    CustomTextField(
                      label: 'Código de 6 dígitos',
                      hintText: '123456',
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(
                        Icons.lock_clock_outlined,
                        color: AppColors.primaryOrange,
                        size: 22,
                      ),
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        errorMessage,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Confirmar e Alterar',
                      onPressed: _onConfirm,
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          setState(() => _localError = null);
                          context.read<AuthBloc>().add(
                            SignInWithPhoneEvent(
                              phoneNumber: widget.phoneNumber,
                            ),
                          );
                        },
                        child: const Text(
                          'Reenviar código SMS',
                          style: TextStyle(
                            color: AppColors.primaryOrange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppPalette palette) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primaryOrange.withAlpha(25),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.sms_outlined,
            color: AppColors.primaryOrange,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Confirmar Telefone',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.close, color: palette.textSecondary),
        ),
      ],
    );
  }
}
