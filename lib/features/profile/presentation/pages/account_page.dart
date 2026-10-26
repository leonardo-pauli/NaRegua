import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/profile/presentation/widgets/account_profile_header.dart';
import 'package:barber_flow/features/profile/presentation/widgets/phone_verification_modal.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  final _phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  String _completePhoneNumber = '';
  String _initialPhone = '';
  String _initialName = '';
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final state = context.read<AuthBloc>().state;
      if (state is AuthSuccess) {
        _populateUserData(state.user);
      }
      _isInitialized = true;
    }
  }

  void _populateUserData(UserEntity user) {
    _nameController.text = user.name;
    _emailController.text = user.email;
    _initialName = user.name;

    if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
      String digits = user.phoneNumber!.replaceAll(RegExp(r'\D'), '');
      if (digits.startsWith('55') && digits.length >= 12) {
        digits = digits.substring(2);
      }
      _phoneController.text = _phoneMaskFormatter.maskText(digits);
      _completePhoneNumber = user.phoneNumber!;
      _initialPhone = user.phoneNumber!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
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

  String _getSanitizedCurrentPhone() {
    if (_completePhoneNumber.isNotEmpty) {
      return _completePhoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    }
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isNotEmpty) {
      return '+55$digits';
    }
    return '';
  }

  Future<void> _onSavePressed() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final currentSanitizedPhone = _getSanitizedCurrentPhone();
    final nameChanged = _nameController.text.trim() != _initialName.trim();
    final phoneChanged = currentSanitizedPhone != _initialPhone;

    if (!nameChanged && !phoneChanged) {
      _showSnackBar('Nenhuma alteração foi realizada.', isError: false);
      return;
    }

    if (phoneChanged) {
      if (currentSanitizedPhone.isEmpty) {
        _showSnackBar('Informe um número de telefone válido.');
        return;
      }
      _showOtpVerificationDialog(currentSanitizedPhone, nameChanged);
      return;
    }

    if (nameChanged) {
      context.read<AuthBloc>().add(
        UpdateProfileEvent(name: _nameController.text.trim()),
      );
    }
  }

  void _showOtpVerificationDialog(
    String targetPhoneNumber,
    bool alsoUpdateName,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PhoneVerificationModal(
          phoneNumber: targetPhoneNumber,
          onVerified: (verificationId, smsCode) {
            Navigator.of(dialogContext).pop();
            context.read<AuthBloc>().add(
              UpdatePhoneNumberEvent(
                verificationId: verificationId,
                smsCode: smsCode,
                newPhoneNumber: targetPhoneNumber,
              ),
            );
            if (alsoUpdateName) {
              context.read<AuthBloc>().add(
                UpdateProfileEvent(name: _nameController.text.trim()),
              );
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthProfileUpdated) {
          _populateUserData(state.user);
          _showSnackBar('Dados atualizados com sucesso!', isError: false);
        } else if (state is AuthError) {
          _showSnackBar(state.message);
        }
      },
      builder: (context, state) {
        final user = state is AuthSuccess ? state.user : null;
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: AppBar(
            backgroundColor: AppColors.white,
            elevation: 0,
            centerTitle: false,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.darkNavy,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Minha Conta',
              style: TextStyle(
                color: AppColors.darkNavy,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AccountProfileHeader(user: user),
                    const SizedBox(height: 32),
                    CustomTextField(
                      label: 'Nome Completo',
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
                    _buildReadOnlyEmailField(),
                    const SizedBox(height: 20),
                    _buildPhoneField(),
                    const SizedBox(height: 36),
                    CustomButton(
                      text: isLoading ? 'Salvando...' : 'Salvar Alterações',
                      onPressed: isLoading ? null : _onSavePressed,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReadOnlyEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'E-mail',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _emailController,
          readOnly: true,
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.textGray,
            fontWeight: FontWeight.w500,
          ),
          decoration: const InputDecoration(
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: 12, right: 8),
              child: Icon(
                Icons.email_outlined,
                color: AppColors.textGray,
                size: 22,
              ),
            ),
            prefixIconConstraints: BoxConstraints(minWidth: 48, minHeight: 48),
            suffixIcon: Tooltip(
              message: 'O e-mail principal não pode ser alterado',
              child: Icon(
                Icons.lock_outline,
                color: AppColors.textGray,
                size: 18,
              ),
            ),
            filled: true,
            fillColor: AppColors.inputFill,
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Número de Celular',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            Text(
              _initialPhone.isNotEmpty ? 'Cadastrado' : 'Não verificado',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _initialPhone.isNotEmpty
                    ? Colors.green.shade700
                    : AppColors.primaryOrange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        IntlPhoneField(
          controller: _phoneController,
          initialCountryCode: 'BR',
          disableLengthCheck: true,
          keyboardType: TextInputType.phone,
          inputFormatters: [_phoneMaskFormatter],
          decoration: const InputDecoration(
            hintText: '11 99999-9999',
            contentPadding: EdgeInsets.symmetric(vertical: 16),
          ),
          invalidNumberMessage: 'Número de celular inválido',
          validator: (phone) {
            if (_phoneController.text.trim().isEmpty) {
              return 'O celular é obrigatório';
            }
            final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
            if (digits.length < 10) {
              return 'Número incompleto (mínimo 10 dígitos com DDD)';
            }
            return null;
          },
          onChanged: (phone) {
            _completePhoneNumber = phone.completeNumber;
          },
        ),
        const SizedBox(height: 4),
        const Text(
          'Ao alterar o número de celular, você receberá um código SMS para confirmar.',
          style: TextStyle(fontSize: 12, color: AppColors.textGray),
        ),
      ],
    );
  }
}
