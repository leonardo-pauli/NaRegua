import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/platform/platform_capabilities.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/web_client_navbar.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/services/image_upload_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/profile/presentation/widgets/account_profile_header.dart';
import 'package:barber_flow/features/profile/presentation/widgets/phone_verification_modal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

typedef ProfilePhotoUploader = Future<String?> Function(ImageSource source);

class AccountPage extends StatefulWidget {
  final ProfilePhotoUploader? onUploadPhoto;

  const AccountPage({super.key, this.onUploadPhoto});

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
  bool _isUploadingPhoto = false;
  bool _pendingPhotoUpdateMessage = false;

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
    if (isError) {
      AppToast.error(context, message);
    } else {
      AppToast.success(context, message);
    }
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

  Future<void> _showPhotoSourceSheet() async {
    if (_isUploadingPhoto) return;

    if (!PlatformCapabilities.supportsCameraCapture) {
      await _pickAndUploadProfilePhoto(ImageSource.gallery);
      return;
    }

    final palette = context.palette;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Alterar foto de perfil',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.primaryOrange,
                ),
                title: Text(
                  'Escolher da galeria',
                  style: TextStyle(color: palette.textPrimary),
                ),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.primaryOrange,
                ),
                title: Text(
                  'Tirar foto com a câmera',
                  style: TextStyle(color: palette.textPrimary),
                ),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null || !mounted) return;
    await _pickAndUploadProfilePhoto(source);
  }

  Future<void> _pickAndUploadProfilePhoto(ImageSource source) async {
    setState(() => _isUploadingPhoto = true);
    try {
      final uploader = widget.onUploadPhoto ??
          (ImageSource s) => ImageUploadService().pickCropAndEncode(
                context,
                source: s,
                title: 'Enquadrar foto de perfil',
                showCircleGuide: true,
                outputSize: 320,
              );

      final uploadedUrl = await uploader(source);
      if (!mounted) return;

      if (uploadedUrl != null && uploadedUrl.trim().isNotEmpty) {
        _pendingPhotoUpdateMessage = true;
        context.read<AuthBloc>().add(
          UpdateProfileEvent(photoUrl: uploadedUrl.trim()),
        );
      }
    } on ImageUploadException catch (e) {
      _showSnackBar(e.message);
    } catch (_) {
      _showSnackBar('Não foi possível atualizar a foto de perfil.');
    } finally {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
      }
    }
  }

  Future<void> _onRefresh() async {
    await context.read<AuthBloc>().refreshUser();
    if (!mounted) return;
    final state = context.read<AuthBloc>().state;
    if (state is AuthSuccess) {
      _populateUserData(state.user);
    }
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

  Future<void> _showDeleteAccountDialog(UserEntity user) async {
    final result = await showDialog<({bool confirmed, String? password})>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DeleteAccountDialog(isBarber: user.role == 'barber'),
    );

    if (result == null || !result.confirmed || !mounted) return;
    context.read<AuthBloc>().add(
      DeleteAccountEvent(password: result.password),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthProfileUpdated) {
          _populateUserData(state.user);
          final message = _pendingPhotoUpdateMessage
              ? 'Foto de perfil atualizada com sucesso!'
              : 'Dados atualizados com sucesso!';
          _pendingPhotoUpdateMessage = false;
          _showSnackBar(message, isError: false);
        } else if (state is AuthAccountDeleted) {
          _pendingPhotoUpdateMessage = false;
          _showSnackBar(
            'Sua conta foi excluída permanentemente.',
            isError: false,
          );
          Navigator.of(context).popUntil((route) => route.isFirst);
        } else if (state is AuthError) {
          _pendingPhotoUpdateMessage = false;
          _showSnackBar(state.message);
        }
      },
      builder: (context, state) {
        final palette = context.palette;
        final user = state is AuthSuccess ? state.user : null;
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: palette.scaffold,
          appBar: ResponsiveLayout.isDesktopWeb(context)
              ? const WebDesktopPageBar(
                  title: 'Minha Conta',
                  backLabel: 'Perfil',
                )
              : AppBar(
                  backgroundColor: palette.scaffold,
                  elevation: 0,
                  centerTitle: false,
                  leading: IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: palette.textPrimary,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Text(
                    'Minha Conta',
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
          body: SafeArea(
            child: AppRefreshIndicator(
              onRefresh: _onRefresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: WebContentContainer(
                  maxWidth: ResponsiveLayout.maxFormWidth,
                  child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AccountProfileHeader(
                        user: user,
                        onChangePhoto: _showPhotoSourceSheet,
                        isUploadingPhoto: _isUploadingPhoto || isLoading,
                      ),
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
                        onPressed:
                            isLoading || _isUploadingPhoto
                                ? null
                                : _onSavePressed,
                      ),
                      if (user != null) ...[
                        const SizedBox(height: 32),
                        Divider(color: palette.divider),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    color: Colors.red.shade400,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Zona de Perigo',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red.shade400,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                user.role == 'barber'
                                    ? 'Excluir sua conta remove permanentemente seu perfil e o cadastro da sua barbearia.'
                                    : 'Excluir sua conta remove permanentemente seus dados de acesso e perfil do Na Régua.',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: palette.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              OutlinedButton.icon(
                                onPressed: isLoading || _isUploadingPhoto
                                    ? null
                                    : () => _showDeleteAccountDialog(user),
                                icon: Icon(
                                  Icons.delete_forever_outlined,
                                  color: Colors.red.shade400,
                                  size: 20,
                                ),
                                label: Text(
                                  'Excluir minha conta',
                                  style: TextStyle(
                                    color: Colors.red.shade400,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.red.shade400),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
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

  Widget _buildReadOnlyEmailField() {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'E-mail',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _emailController,
          readOnly: true,
          style: TextStyle(
            fontSize: 15,
            color: palette.textSecondary,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 12, right: 8),
              child: Icon(
                Icons.email_outlined,
                color: palette.textSecondary,
                size: 22,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 48,
              minHeight: 48,
            ),
            suffixIcon: Tooltip(
              message: 'O e-mail principal não pode ser alterado',
              child: Icon(
                Icons.lock_outline,
                color: palette.textSecondary,
                size: 18,
              ),
            ),
            filled: true,
            fillColor: palette.surfaceElevated,
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Número de Celular',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
              ),
            ),
            Text(
              _initialPhone.isNotEmpty ? 'Cadastrado' : 'Não verificado',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _initialPhone.isNotEmpty
                    ? AppColors.success
                    : palette.brandOrange,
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
          style: TextStyle(color: palette.textPrimary),
          dropdownTextStyle: TextStyle(color: palette.textPrimary),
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
        Text(
          'Ao alterar o número de celular, você receberá um código SMS para confirmar.',
          style: TextStyle(fontSize: 12, color: palette.textSecondary),
        ),
      ],
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  final bool isBarber;

  const _DeleteAccountDialog({required this.isBarber});

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _confirmController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  bool get _canConfirm => _confirmController.text.trim().toUpperCase() == 'EXCLUIR';

  @override
  void dispose() {
    _confirmController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AlertDialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(Icons.delete_forever_rounded, color: Colors.red.shade400),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Excluir conta permanentemente',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.isBarber
                  ? 'Esta ação não pode ser desfeita. Seu perfil e os dados da sua barbearia serão removidos permanentemente.'
                  : 'Esta ação não pode ser desfeita. Seu perfil e acesso ao aplicativo serão removidos permanentemente.',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Digite EXCLUIR para confirmar:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _confirmController,
              textCapitalization: TextCapitalization.characters,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: palette.textPrimary),
              decoration: const InputDecoration(hintText: 'EXCLUIR'),
            ),
            const SizedBox(height: 14),
            Text(
              'Senha atual (se entrou com e-mail e senha):',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: TextStyle(color: palette.textPrimary),
              decoration: InputDecoration(
                hintText: 'Opcional para login com Google',
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancelar', style: TextStyle(color: palette.textSecondary)),
        ),
        ElevatedButton(
          onPressed: _canConfirm
              ? () => Navigator.pop(context, (
                  confirmed: true,
                  password: _passwordController.text.trim().isEmpty
                      ? null
                      : _passwordController.text.trim(),
                ))
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade600,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text('Excluir conta'),
        ),
      ],
    );
  }
}
