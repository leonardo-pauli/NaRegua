import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';

class SecurityPage extends StatelessWidget {
  const SecurityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final parentState = context.watch<AuthBloc>().state;
    final userEmail = parentState is AuthSuccess ? parentState.user.email : '';

    return BlocProvider(
      create: (_) => sl<AuthBloc>(),
      child: _SecurityView(userEmail: userEmail),
    );
  }
}

class _SecurityView extends StatefulWidget {
  final String userEmail;

  const _SecurityView({required this.userEmail});

  @override
  State<_SecurityView> createState() => _SecurityViewState();
}

class _SecurityViewState extends State<_SecurityView> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _onChangePassword() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      UpdatePasswordEvent(newPassword: _newPasswordController.text.trim()),
    );
  }

  void _sendResetEmail() {
    if (widget.userEmail.isEmpty) {
      _showSnackBar(
        'Nenhum e-mail associado a esta conta para envio de redefinição.',
      );
      return;
    }
    context.read<AuthBloc>().add(ResetPasswordEvent(email: widget.userEmail));
  }

  @override
  Widget build(BuildContext context) {
    final hasEmail = widget.userEmail.isNotEmpty;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is PasswordUpdated) {
          _newPasswordController.clear();
          _confirmPasswordController.clear();
          _showSnackBar('Senha alterada com sucesso!', isError: false);
          Navigator.pop(context);
        } else if (state is PasswordResetSent) {
          _showSnackBar(
            'Link de redefinição enviado para ${widget.userEmail}!',
            isError: false,
          );
        } else if (state is AuthError) {
          _showSnackBar(state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: AppBar(
            backgroundColor: AppColors.white,
            elevation: 0,
            centerTitle: false,
            iconTheme: const IconThemeData(color: AppColors.darkNavy),
            title: const Text(
              'Segurança da Conta',
              style: TextStyle(
                color: AppColors.darkNavy,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSecurityBanner(hasEmail),
                    const SizedBox(height: 28),
                    CustomTextField(
                      label: 'Nova Senha',
                      hintText: 'Digite sua nova senha',
                      controller: _newPasswordController,
                      isPassword: true,
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: AppColors.darkNavy,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Informe a nova senha';
                        }
                        if (value.length < 6) {
                          return 'A senha deve conter no mínimo 6 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      label: 'Confirmar Nova Senha',
                      hintText: 'Digite novamente a nova senha',
                      controller: _confirmPasswordController,
                      isPassword: true,
                      prefixIcon: const Icon(
                        Icons.lock_reset_outlined,
                        color: AppColors.darkNavy,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Confirme a nova senha';
                        }
                        if (value != _newPasswordController.text) {
                          return 'As senhas não coincidem';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    CustomButton(
                      text: 'Atualizar Senha',
                      isLoading: isLoading,
                      onPressed: _onChangePassword,
                    ),
                    if (hasEmail) ...[
                      const SizedBox(height: 20),
                      Center(
                        child: TextButton.icon(
                          onPressed: isLoading ? null : _sendResetEmail,
                          icon: const Icon(
                            Icons.mail_outline,
                            color: AppColors.primaryOrange,
                            size: 20,
                          ),
                          label: const Text(
                            'Esqueci minha senha atual',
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildSecurityBanner(bool hasEmail) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryOrange.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: AppColors.primaryOrange,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Proteja sua conta',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkNavy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasEmail
                      ? 'Cadastre uma nova senha com no mínimo 6 dígitos.'
                      : 'Sua conta utiliza autenticação por telefone.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textGray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
