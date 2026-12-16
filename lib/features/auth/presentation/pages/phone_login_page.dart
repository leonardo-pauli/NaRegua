import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/auth/presentation/widgets/auth_header.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});

  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  String? _verificationId;
  String _completePhoneNumber = '';

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _onSendOtp() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_completePhoneNumber.isEmpty) {
        _showSnackBar('Insira um número de telefone válido');
        return;
      }

      // Sanitize phone number (remove any formatting characters except the + sign)
      final sanitizedPhone = _completePhoneNumber.replaceAll(
        RegExp(r'[^\d+]'),
        '',
      );

      context.read<AuthBloc>().add(
        SignInWithPhoneEvent(phoneNumber: sanitizedPhone),
      );
    }
  }

  void _onVerifyOtp() {
    if (_otpController.text.length >= 6 && _verificationId != null) {
      context.read<AuthBloc>().add(
        VerifyOtpEvent(
          verificationId: _verificationId!,
          smsCode: _otpController.text.trim(),
        ),
      );
    } else {
      _showSnackBar('Insira um código válido de 6 dígitos');
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (isError) {
      AppToast.error(context, message);
    } else {
      AppToast.success(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final heroHeight = screenHeight * 0.40;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            final greetingName = state.user.displayName;
            _showSnackBar('Bem-vindo, $greetingName!', isError: false);
          } else if (state is AuthError) {
            _showSnackBar(state.message);
          } else if (state is AuthOtpSent) {
            setState(() {
              _verificationId = state.verificationId;
            });
            _showSnackBar('Código SMS enviado com sucesso!', isError: false);
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          if (ResponsiveLayout.isDesktopWeb(context)) {
            return WebSplitAuthScaffold(
              headline: 'Entre rápido\ncom seu celular.',
              subtitle:
                  'Receba um código SMS de 6 dígitos para acessar seus agendamentos e barbearias favoritas sem precisar decorar senhas.',
              highlights: const [
                'Código de verificação único enviado por SMS',
                'Acesso sincronizado entre computador e celular',
                'Segurança garantida pelo Firebase Auth',
              ],
              formChild: _buildFormContent(isLoading),
            );
          }

          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            extendBodyBehindAppBar: true,
            body: Stack(
              children: [
                AuthHeader(height: heroHeight),
                SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    children: [
                      SizedBox(height: heroHeight - 30),
                      _buildFormCard(screenHeight, isLoading),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFormCard(double screenHeight, bool isLoading) {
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
      child: _buildFormContent(isLoading),
    );
  }

  Widget _buildFormContent(bool isLoading) {
    final palette = context.palette;

    return Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _verificationId == null
                  ? 'Entrar com Celular 📱'
                  : 'Verificar Código 🔒',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _verificationId == null
                  ? 'Você receberá um SMS de verificação.'
                  : 'Insira o código de 6 dígitos enviado para o seu celular.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),

            if (_verificationId == null) ...[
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
                    disableLengthCheck:
                        true, // Desabilita para não conflitar com a máscara visual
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
                        return 'Insira o número de celular';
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
              const SizedBox(height: 32),
              CustomButton(
                text: isLoading ? 'Enviando SMS...' : 'Receber Código',
                onPressed: isLoading ? null : _onSendOtp,
              ),
            ] else ...[
              CustomTextField(
                label: 'Código SMS',
                hintText: '123456',
                controller: _otpController,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(
                  Icons.message,
                  color: AppColors.primaryOrange,
                  size: 22,
                ),
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: isLoading ? 'Verificando...' : 'Verificar e Entrar',
                onPressed: isLoading ? null : _onVerifyOtp,
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  setState(() {
                    _verificationId = null;
                    _otpController.clear();
                  });
                },
                child: const Text('Mudar número de telefone'),
              ),
            ],
          ],
        ),
      );
  }
}
