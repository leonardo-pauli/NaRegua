import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/web_client_navbar.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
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
    if (isError) {
      AppToast.error(context, message);
    } else {
      AppToast.success(context, message);
    }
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
        final palette = context.palette;
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: palette.scaffold,
          appBar: ResponsiveLayout.isDesktopWeb(context)
              ? const WebDesktopPageBar(
                  title: 'Segurança da Conta',
                  backLabel: 'Perfil',
                )
              : AppBar(
                  backgroundColor: palette.scaffold,
                  elevation: 0,
                  centerTitle: false,
                  iconTheme: IconThemeData(color: palette.textPrimary),
                  title: Text(
                    'Segurança da Conta',
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: WebContentContainer(
                maxWidth: 640,
                child: Container(
                  padding: ResponsiveLayout.isDesktopWeb(context)
                      ? const EdgeInsets.all(28)
                      : EdgeInsets.zero,
                  decoration: ResponsiveLayout.isDesktopWeb(context)
                      ? BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: palette.border),
                          boxShadow: [
                            BoxShadow(
                              color: palette.cardShadow,
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        )
                      : null,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSecurityBanner(palette, hasEmail),
                        const SizedBox(height: 28),
                        CustomTextField(
                          label: 'Nova Senha',
                          hintText: 'Digite sua nova senha',
                          controller: _newPasswordController,
                          isPassword: true,
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: palette.brandPurple,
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
                          prefixIcon: Icon(
                            Icons.lock_reset_outlined,
                            color: palette.brandPurple,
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
                              icon: Icon(
                                Icons.mail_outline,
                                color: palette.brandOrange,
                                size: 20,
                              ),
                              label: Text(
                                'Esqueci minha senha atual',
                                style: TextStyle(
                                  color: palette.brandOrange,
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildSecurityBanner(AppPalette palette, bool hasEmail) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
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
                Text(
                  'Proteja sua conta',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasEmail
                      ? 'Cadastre uma nova senha com no mínimo 6 dígitos.'
                      : 'Sua conta utiliza autenticação por telefone.',
                  style: TextStyle(
                    fontSize: 13,
                    color: palette.textSecondary,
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
