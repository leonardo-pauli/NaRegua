import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/services/notification_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/usecases/create_appointment.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:barber_flow/features/booking/presentation/widgets/pix_copy_card.dart';

class PaymentSummaryPage extends StatefulWidget {
  final BookingEntity booking;

  const PaymentSummaryPage({super.key, required this.booking});

  @override
  State<PaymentSummaryPage> createState() => _PaymentSummaryPageState();
}

class _PaymentSummaryPageState extends State<PaymentSummaryPage> {
  String _selectedPaymentMethod = 'app';
  bool _isSubmitting = false;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _selectedPaymentMethod = widget.booking.barberShop.hasPixKey
        ? 'pix'
        : widget.booking.paymentMethod;
    _notesController = TextEditingController(text: widget.booking.notes ?? '');
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _onConfirm() async {
    if (_isSubmitting) return;

    final isAuthenticated = context.read<AuthBloc>().state is AuthSuccess;
    if (!isAuthenticated) {
      final shouldLogin = await _showAuthRequiredSheet();
      if (shouldLogin != true || !mounted) return;

      await Navigator.pushNamed(
        context,
        AppRouter.login,
        arguments: 'Entre ou crie sua conta para confirmar seu agendamento',
      );
      if (!mounted) return;

      if (context.read<AuthBloc>().state is! AuthSuccess) return;
    }

    await _completeBooking();
  }

  Future<bool?> _showAuthRequiredSheet() {
    final palette = context.palette;

    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.lock_outline,
                size: 40,
                color: palette.brandOrange,
              ),
              const SizedBox(height: 16),
              Text(
                'Entre para confirmar',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Seu horário e serviços já estão prontos. Faça login ou crie uma conta rápida para concluir o agendamento.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: palette.textSecondary),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryOrange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Entrar ou Criar Conta',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Agora não',
                  style: TextStyle(color: palette.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _completeBooking() async {
    setState(() => _isSubmitting = true);

    widget.booking.paymentMethod = _selectedPaymentMethod;
    final trimmedNotes = _notesController.text.trim();
    widget.booking.notes = trimmedNotes.isEmpty ? null : trimmedNotes;

    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess && sl.isRegistered<CreateAppointment>()) {
      final appointment = AppointmentEntity(
        id: widget.booking.id,
        barberShopId: widget.booking.barberShop.id,
        barberShopName: widget.booking.barberShop.name,
        clientId: authState.user.uid,
        clientName: authState.user.displayName,
        clientPhone: authState.user.phoneNumber ?? '',
        servicesSummary: widget.booking.servicesSummary,
        totalPrice: widget.booking.totalPrice,
        totalDurationMinutes: widget.booking.totalDurationMinutes,
        scheduledDate: widget.booking.selectedDate ?? DateTime.now(),
        scheduledTime: widget.booking.selectedTime ?? '09:00',
        professionalName: widget.booking.professionalLabel,
        paymentMethod: widget.booking.paymentMethod,
        notes: trimmedNotes,
        status: BookingStatus.pending,
      );

      final result = await sl<CreateAppointment>()(appointment);
      if (!mounted) return;

      final errorMessage = result.fold<String?>(
        (failure) => failure.message,
        (_) => null,
      );
      if (errorMessage != null) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }

    bookingStore.addBooking(widget.booking);
    if (widget.booking.selectedDate != null &&
        widget.booking.selectedTime != null) {
      await NotificationService.instance.scheduleAppointmentReminder(
        appointmentId: widget.booking.id,
        barberShopName: widget.booking.barberShop.name,
        scheduledDate: widget.booking.selectedDate!,
        scheduledTime: widget.booking.selectedTime!,
      );
    }
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    final showPixInDialog =
        _selectedPaymentMethod == 'pix' && widget.booking.barberShop.hasPixKey;
    final shop = widget.booking.barberShop;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Icon(Icons.check_circle, color: Colors.green, size: 64),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Agendamento Confirmado!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (showPixInDialog) ...[
                const SizedBox(height: 14),
                PixCopyCard(
                  pixKey: shop.pixKey,
                  merchantName: shop.pixHolderName.isNotEmpty
                      ? shop.pixHolderName
                      : shop.name,
                  amount: widget.booking.totalPrice,
                  txId: widget.booking.id,
                  barbershopPhone: shop.phoneNumber,
                ),
              ],
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/home',
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkNavy,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Voltar ao Início',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final services = widget.booking.selectedServices;
    final date = widget.booking.selectedDate!;
    final time = widget.booking.selectedTime!;
    final totalSteps = widget.booking.barberShop.isSoloBarber ? 3 : 4;

    final subtotal = widget.booking.totalPrice;
    const serviceFee = 2.0;
    final total = subtotal + serviceFee;

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: AppBar(
        backgroundColor: palette.scaffold,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              'Resumo e Pagamento',
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Passo $totalSteps de $totalSteps',
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(palette, 'Detalhes do Agendamento'),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow(
                          palette,
                          services.length > 1 ? 'Serviços' : 'Serviço',
                          widget.booking.servicesSummary,
                        ),
                        const Divider(height: 24),
                        _buildSummaryRow(
                          palette,
                          'Duração estimada',
                          widget.booking.formattedTotalDuration,
                        ),
                        if (!widget.booking.barberShop.isSoloBarber) ...[
                          const Divider(height: 24),
                          _buildSummaryRow(
                            palette,
                            'Profissional',
                            widget.booking.professionalLabel,
                          ),
                        ],
                        const Divider(height: 24),
                        _buildSummaryRow(
                          palette,
                          'Data',
                          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
                        ),
                        const Divider(height: 24),
                        _buildSummaryRow(palette, 'Hora', time),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle(palette, 'Observações (opcional)'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    maxLines: 2,
                    maxLength: 140,
                    style: TextStyle(color: palette.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Ex.: degradê na zero, barba desenhada...',
                      hintStyle: TextStyle(color: palette.textMuted, fontSize: 14),
                      filled: true,
                      fillColor: palette.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: palette.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: palette.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle(palette, 'Resumo de Valores'),
                  const SizedBox(height: 16),
                  ...services.map(
                    (service) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _buildPriceRow(palette, service.name, service.price),
                    ),
                  ),
                  _buildPriceRow(palette, 'Taxa de Serviço', serviceFee),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(),
                  ),
                  _buildPriceRow(palette, 'Total', total, isTotal: true),

                  const SizedBox(height: 32),

                  _buildSectionTitle(palette, 'Método de Pagamento'),
                  const SizedBox(height: 16),
                  if (widget.booking.barberShop.hasPixKey) ...[
                    _buildPaymentOption(
                      palette,
                      'pix',
                      'Pix (Copia e Cola)',
                      Icons.pix_rounded,
                    ),
                    const SizedBox(height: 12),
                  ] else ...[
                    _buildPaymentOption(
                      palette,
                      'app',
                      'Pagar agora pelo App',
                      Icons.credit_card,
                    ),
                    const SizedBox(height: 12),
                  ],
                  _buildPaymentOption(
                    palette,
                    'person',
                    'Pagar no local',
                    Icons.storefront,
                  ),

                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: palette.brandOrange,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.booking.barberShop.cancellationPolicyHours > 0
                                ? 'Cancelamento ou remarcação gratuita até ${widget.booking.barberShop.cancellationPolicyHours}h antes do horário marcado.'
                                : 'Cancelamento ou remarcação livre pelo aplicativo.',
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border(top: BorderSide(color: palette.border)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _onConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryOrange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Confirmar R\$ ${total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(AppPalette palette, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: palette.textPrimary,
      ),
    );
  }

  Widget _buildSummaryRow(AppPalette palette, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: palette.textSecondary, fontSize: 14),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(
    AppPalette palette,
    String label,
    double value, {
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? palette.textPrimary : palette.textSecondary,
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          'R\$ ${value.toStringAsFixed(2)}',
          style: TextStyle(
            color: isTotal ? palette.brandOrange : palette.textPrimary,
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOption(
    AppPalette palette,
    String value,
    String title,
    IconData icon,
  ) {
    final isSelected = _selectedPaymentMethod == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? palette.brandPurple.withValues(alpha: 0.12)
              : palette.surface,
          border: Border.all(
            color: isSelected ? palette.brandOrange : palette.border,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? palette.brandOrange : palette.textSecondary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? palette.textPrimary : palette.textSecondary,
                ),
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? palette.brandOrange : palette.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
