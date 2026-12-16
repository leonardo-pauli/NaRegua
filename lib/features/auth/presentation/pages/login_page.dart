import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/widgets/social_login_button.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/auth/presentation/widgets/auth_header.dart';

class LoginPage extends StatefulWidget {
  final String? promptMessage;

  const LoginPage({super.key, this.promptMessage});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
        SignInWithEmailEvent(
          email: _emailController.text,
          password: _passwordController.text,
        ),
      );
    }
  }

  void _onGoogleLoginPressed() {
    context.read<AuthBloc>().add(const SignInWithGoogleEvent());
  }

  void _navigateToRegister() {
    Navigator.pushNamed(context, AppRouter.register);
  }

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.fixed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final heroHeight = screenHeight * 0.40;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            _showSnackBar('Bem-vindo, ${state.user.name}!', isError: false);
          } else if (state is AuthError) {
            _showSnackBar(state.message);
          }
        },
        child: ResponsiveLayout.isDesktopWeb(context)
            ? WebSplitAuthScaffold(
                headline: 'Seu estilo merece\nhorário marcado.',
                subtitle:
                    'Acesse sua conta para gerenciar agendamentos, acompanhar suas barbearias favoritas ou controlar sua agenda profissional.',
                highlights: const [
                  'Confirmação imediata na agenda real da barbearia',
                  'Pagamento direto no local, sem taxas escondidas',
                  'Painel completo para barbeiros autônomos e equipes',
                ],
                formChild: _buildFormBody(context),
              )
            : Scaffold(
                body: Stack(
                  children: [
                    AuthHeader(height: heroHeight),
                    SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        children: [
                          SizedBox(height: heroHeight - 30),
                          _buildFormCard(screenHeight),
                        ],
                      ),
                    ),
                    if (Navigator.canPop(context))
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildFormCard(double screenHeight) {
    final palette = context.palette;

    return Container(
      constraints: BoxConstraints(minHeight: screenHeight * 0.65),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
      child: _buildFormBody(context),
    );
  }

  Widget _buildFormBody(BuildContext context) {
    final palette = context.palette;
    return Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Bem-vindo de volta! 👋',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              widget.promptMessage ?? 'Faça login para acessar sua conta',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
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
                if (value == null || value.isEmpty) {
                  return 'O e-mail é obrigatório';
                }
                if (!value.contains('@')) return 'E-mail inválido';
                return null;
              },
            ),
            const SizedBox(height: 20),
            CustomTextField(
              label: 'Senha',
              hintText: '••••••••',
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
                return null;
              },
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, AppRouter.forgotPassword);
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryOrange,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                ),
                child: const Text(
                  'Esqueceu a senha?',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ),
            const SizedBox(height: 20),
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                return CustomButton(
                  text: state is AuthLoading ? 'Entrando...' : 'Entrar',
                  onPressed: state is AuthLoading ? null : _onLoginPressed,
                );
              },
            ),
            const SizedBox(height: 28),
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
            const SizedBox(height: 28),
            SocialLoginButton(
              text: 'Continuar com Google',
              iconWidget: AppIcons.google(size: 22),
              onPressed: _onGoogleLoginPressed,
            ),
            const SizedBox(height: 12),
            SocialLoginButton(
              text: 'Entrar com o telefone',
              icon: Icons.phone,
              onPressed: () {
                Navigator.pushNamed(context, AppRouter.phoneLogin);
              },
            ),
            const SizedBox(height: 32),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Ainda não tem conta? ',
                  style: TextStyle(color: palette.textSecondary, fontSize: 14),
                ),
                GestureDetector(
                  onTap: _navigateToRegister,
                  child: Text(
                    'Cadastre-se',
                    style: TextStyle(
                      color: palette.brandOrange,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
  }
}
