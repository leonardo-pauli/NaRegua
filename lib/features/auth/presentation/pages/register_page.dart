import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/widgets/social_login_button.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class RegisterPage extends StatefulWidget {
  final String initialRole;

  const RegisterPage({super.key, this.initialRole = 'client'});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {"#": RegExp(r'[0-9]')},
  );
  String _completePhoneNumber = '';
  late String _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole == 'barber' ? 'barber' : 'client';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onRegisterPressed() {
    if (_formKey.currentState?.validate() ?? false) {
      String? sanitizedPhone;
      if (_completePhoneNumber.isNotEmpty) {
        sanitizedPhone = _completePhoneNumber.replaceAll(
          RegExp(r'[^\d+]'),
          '',
        );
      } else if (_phoneController.text.isNotEmpty) {
        final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
        if (digits.isNotEmpty) {
          sanitizedPhone = '+55$digits';
        }
      }

      context.read<AuthBloc>().add(
        SignUpWithEmailEvent(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          phoneNumber: sanitizedPhone,
          role: _selectedRole,
        ),
      );
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildRoleSelector() {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _RoleOptionButton(
              label: 'Sou Cliente',
              icon: Icons.person_outline,
              isSelected: _selectedRole == 'client',
              onTap: () => setState(() => _selectedRole = 'client'),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _RoleOptionButton(
              label: 'Sou Barbeiro',
              icon: Icons.storefront_outlined,
              isSelected: _selectedRole == 'barber',
              onTap: () => setState(() => _selectedRole = 'barber'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDarkMode;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            _showSnackBar('Conta criada com sucesso!', isError: false);
          } else if (state is AuthError) {
            _showSnackBar(state.message);
          }
        },
        child: ResponsiveLayout.isDesktopWeb(context)
            ? WebSplitAuthScaffold(
                headline: _selectedRole == 'barber'
                    ? 'Leve sua barbearia\npara o próximo nível.'
                    : 'Agende seu corte\nem poucos cliques.',
                subtitle: _selectedRole == 'barber'
                    ? 'Agenda inteligente, controle financeiro, CRM de clientes e página própria para divulgar no WhatsApp e Instagram.'
                    : 'Crie sua conta grátis para salvar barbearias favoritas, remarcar horários e acompanhar seu histórico.',
                highlights: _selectedRole == 'barber'
                    ? const [
                        'Agenda em tempo real com bloqueio automático de conflitos',
                        'Painel financeiro, comissões da equipe e CRM de clientes',
                        'Link exclusivo de agendamento para bio do Instagram',
                      ]
                    : const [
                        'Agendamento rápido sem precisar esperar resposta',
                        'Portfólio real dos barbeiros e avaliações de clientes',
                        'Remarcação e controle fácil direto pelo navegador ou app',
                      ],
                formChild: _buildFormContent(
                  context,
                  palette,
                  showInlineBackButton: false,
                ),
              )
            : Scaffold(
                backgroundColor: palette.scaffold,
                body: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildFormContent(
                      context,
                      palette,
                      showInlineBackButton: true,
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildFormContent(
    BuildContext context,
    AppPalette palette, {
    required bool showInlineBackButton,
  }) {
    return Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showInlineBackButton) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 22,
                            color: palette.textPrimary,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: palette.surfaceElevated,
                            padding: const EdgeInsets.all(10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    Text(
                      _selectedRole == 'barber'
                          ? 'Conta de Barbeiro ✂️'
                          : 'Crie sua conta ✂️',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedRole == 'barber'
                          ? 'Cadastre-se para configurar sua barbearia e gerenciar seus clientes.'
                          : 'Preencha os dados abaixo para se cadastrar.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    _buildRoleSelector(),
                    const SizedBox(height: 24),
                    CustomTextField(
                      label: 'Nome Completo',
                      hintText: 'Digite seu nome',
                      controller: _nameController,
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: AppColors.primaryOrange,
                        size: 22,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'O nome é obrigatório';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      label: 'E-mail',
                      hintText: 'seunome@email.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: AppColors.primaryOrange,
                        size: 22,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'O e-mail é obrigatório';
                        }
                        if (!value.contains('@')) return 'E-mail inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Número de Celular',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        IntlPhoneField(
                          controller: _phoneController,
                          initialCountryCode: 'BR',
                          disableLengthCheck: true,
                          keyboardType: TextInputType.phone,
                          style: TextStyle(color: palette.textPrimary),
                          dropdownTextStyle: TextStyle(color: palette.textPrimary),
                          inputFormatters: [_phoneMaskFormatter],
                          decoration: const InputDecoration(
                            hintText: '11 99999-9999',
                            contentPadding: EdgeInsets.symmetric(vertical: 16),
                          ),
                          invalidNumberMessage: 'Número de telefone inválido',
                          validator: (phone) {
                            if (_phoneController.text.trim().isEmpty) {
                              return 'O celular é obrigatório';
                            }
                            final digits = _phoneController.text.replaceAll(
                              RegExp(r'\D'),
                              '',
                            );
                            if (digits.length < 10) {
                              return 'Número incompleto (mínimo 10 dígitos com DDD)';
                            }
                            return null;
                          },
                          onChanged: (phone) {
                            _completePhoneNumber = phone.completeNumber;
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      label: 'Senha',
                      hintText: 'Crie uma senha forte',
                      controller: _passwordController,
                      isPassword: true,
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: AppColors.primaryOrange,
                        size: 22,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'A senha é obrigatória';
                        }
                        if (value.length < 6) {
                          return 'A senha deve ter pelo menos 6 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        return CustomButton(
                          text: state is AuthLoading
                              ? 'Cadastrando...'
                              : 'Cadastrar',
                          onPressed: state is AuthLoading
                              ? null
                              : _onRegisterPressed,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'OU',
                            style: TextStyle(
                              color: palette.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SocialLoginButton(
                      text: 'Cadastrar com o telefone',
                      icon: Icons.phone,
                      onPressed: () {
                        Navigator.pushNamed(context, AppRouter.phoneLogin);
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Já tem uma conta? ',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text(
                            'Entrar',
                            style: TextStyle(
                              color: palette.brandOrange,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              );
  }
}

class _RoleOptionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleOptionButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: isSelected ? AppColors.primaryOrange : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? AppColors.white : palette.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? AppColors.white : palette.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
