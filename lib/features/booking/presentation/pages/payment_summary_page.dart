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
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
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
              const Icon(
                Icons.lock_outline,
                size: 40,
                color: AppColors.darkNavy,
              ),
              const SizedBox(height: 16),
              const Text(
                'Entre para confirmar',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkNavy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Seu horário e serviços já estão prontos. Faça login ou crie uma conta rápida para concluir o agendamento.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkNavy,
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
                  style: TextStyle(color: Colors.grey[600]),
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
    final services = widget.booking.selectedServices;
    final date = widget.booking.selectedDate!;
    final time = widget.booking.selectedTime!;
    final totalSteps = widget.booking.barberShop.isSoloBarber ? 3 : 4;

    final subtotal = widget.booking.totalPrice;
    const serviceFee = 2.0;
    final total = subtotal + serviceFee;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            const Text(
              'Resumo e Pagamento',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Passo $totalSteps de $totalSteps',
              style: TextStyle(
                color: Colors.grey[500],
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
                  _buildSectionTitle('Detalhes do Agendamento'),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow(
                          services.length > 1 ? 'Serviços' : 'Serviço',
                          widget.booking.servicesSummary,
                        ),
                        const Divider(height: 24),
                        _buildSummaryRow(
                          'Duração estimada',
                          widget.booking.formattedTotalDuration,
                        ),
                        if (!widget.booking.barberShop.isSoloBarber) ...[
                          const Divider(height: 24),
                          _buildSummaryRow(
                            'Profissional',
                            widget.booking.professionalLabel,
                          ),
                        ],
                        const Divider(height: 24),
                        _buildSummaryRow(
                          'Data',
                          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
                        ),
                        const Divider(height: 24),
                        _buildSummaryRow('Hora', time),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle('Observações (opcional)'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    maxLines: 2,
                    maxLength: 140,
                    decoration: InputDecoration(
                      hintText: 'Ex.: degradê na zero, barba desenhada...',
                      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                      filled: true,
                      fillColor: Colors.grey[50],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle('Resumo de Valores'),
                  const SizedBox(height: 16),
                  ...services.map(
                    (service) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _buildPriceRow(service.name, service.price),
                    ),
                  ),
                  _buildPriceRow('Taxa de Serviço', serviceFee),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(),
                  ),
                  _buildPriceRow('Total', total, isTotal: true),

                  const SizedBox(height: 32),

                  _buildSectionTitle('Método de Pagamento'),
                  const SizedBox(height: 16),
                  if (widget.booking.barberShop.hasPixKey) ...[
                    _buildPaymentOption(
                      'pix',
                      'Pix (Copia e Cola)',
                      Icons.pix_rounded,
                    ),
                    const SizedBox(height: 12),
                  ] else ...[
                    _buildPaymentOption(
                      'app',
                      'Pagar agora pelo App',
                      Icons.credit_card,
                    ),
                    const SizedBox(height: 12),
                  ],
                  _buildPaymentOption(
                    'person',
                    'Pagar no local',
                    Icons.storefront,
                  ),

                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.darkNavy.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.darkNavy,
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
                              color: Colors.grey[700],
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
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _onConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkNavy,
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.darkNavy,
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.darkNavy,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, double value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? AppColors.darkNavy : Colors.grey[600],
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          'R\$ ${value.toStringAsFixed(2)}',
          style: TextStyle(
            color: AppColors.darkNavy,
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOption(String value, String title, IconData icon) {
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
              ? AppColors.darkNavy.withValues(alpha: 0.05)
              : Colors.white,
          border: Border.all(
            color: isSelected ? AppColors.darkNavy : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.darkNavy : Colors.grey[500],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? AppColors.darkNavy : Colors.grey[600],
                ),
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.darkNavy : Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }
}
