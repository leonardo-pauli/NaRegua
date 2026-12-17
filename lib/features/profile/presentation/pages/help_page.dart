import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/web_client_navbar.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef SupportTicketSubmitter = Future<void> Function(
  Map<String, dynamic> ticketData,
);

class HelpPage extends StatefulWidget {
  final SupportTicketSubmitter? onSubmitTicket;

  const HelpPage({super.key, this.onSubmitTicket});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  static const List<String> _categories = [
    'Agendamento',
    'Minha Conta',
    'Barbearia',
    'Outro',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  String _selectedCategory = _categories.first;
  bool _initializedFromAuth = false;
  bool _isSubmitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromAuth) {
      final authState = _readAuthState(context);
      if (authState is AuthSuccess) {
        _nameController.text = authState.user.name;
        _emailController.text = authState.user.email;
      }
      _initializedFromAuth = true;
    }
  }

  AuthState? _readAuthState(BuildContext context) {
    try {
      return context.read<AuthBloc>().state;
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitTicket() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    try {
      final authState = _readAuthState(context);
      final currentUser = authState is AuthSuccess ? authState.user : null;

      final payload = <String, dynamic>{
        'userId': currentUser?.uid ?? '',
        'userRole': currentUser?.role ?? 'guest',
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'category': _selectedCategory,
        'message': _messageController.text.trim(),
        'status': 'open',
      };

      if (widget.onSubmitTicket != null) {
        await widget.onSubmitTicket!(payload);
      } else {
        await FirebaseFirestore.instance.collection('support_tickets').add({
          ...payload,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      AppToast.success(
        context,
        'Chamado enviado com sucesso! Retornaremos no seu e-mail.',
      );
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        _messageController.clear();
      }
    } catch (_) {
      if (!mounted) return;
      AppToast.error(
        context,
        'Não foi possível enviar sua mensagem agora. Tente novamente.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: ResponsiveLayout.isDesktopWeb(context)
          ? const WebDesktopPageBar(
              title: 'Ajuda e Suporte',
              backLabel: 'Perfil',
            )
          : AppBar(
              backgroundColor: palette.scaffold,
              elevation: 0,
              centerTitle: false,
              iconTheme: IconThemeData(color: palette.textPrimary),
              title: Text(
                'Ajuda e Suporte',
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
            maxWidth: ResponsiveLayout.maxFormWidth,
            child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: palette.surfaceElevated,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: palette.border),
                    ),
                    child: Icon(
                      Icons.live_help_outlined,
                      size: 64,
                      color: palette.brandOrange,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Como podemos ajudar\nvocê hoje?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Preencha seus dados e descreva sua dúvida\nou necessidade para que possamos te ajudar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Assunto',
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories.map((category) {
                    final selected = _selectedCategory == category;
                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      onSelected: _isSubmitting
                          ? null
                          : (_) => setState(() => _selectedCategory = category),
                      selectedColor: palette.brandOrange.withValues(alpha: 0.16),
                      backgroundColor: palette.surface,
                      side: BorderSide(
                        color: selected ? palette.brandOrange : palette.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? palette.brandOrange
                            : palette.textSecondary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text(
                  'Nome completo',
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  enabled: !_isSubmitting,
                  style: TextStyle(color: palette.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Digite seu nome completo',
                    prefixIcon: Icon(
                      Icons.person_outline,
                      color: palette.brandPurple,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 2) {
                      return 'Informe seu nome completo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'E-mail',
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  enabled: !_isSubmitting,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(color: palette.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Digite seu e-mail',
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      color: palette.brandPurple,
                    ),
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty || !trimmed.contains('@')) {
                      return 'Informe um e-mail válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Descrição',
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _messageController,
                  enabled: !_isSubmitting,
                  maxLines: 5,
                  style: TextStyle(color: palette.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Descreva detalhadamente como podemos te ajudar...',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 10) {
                      return 'Descreva sua dúvida com pelo menos 10 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitTicket,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryOrange,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Enviar Mensagem',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}
