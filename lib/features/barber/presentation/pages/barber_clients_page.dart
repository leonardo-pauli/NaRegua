import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_client_summary.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_state.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BarberClientsPage extends StatefulWidget {
  const BarberClientsPage({super.key});

  @override
  State<BarberClientsPage> createState() => _BarberClientsPageState();
}

class _BarberClientsPageState extends State<BarberClientsPage> {
  final _searchController = TextEditingController();
  String _query = '';
  BarberClientsSort _sort = BarberClientsSort.recent;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (_searchController.text != _query) {
        setState(() => _query = _searchController.text);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh(BuildContext context) async {
    final tasks = <Future<void>>[
      context.read<BarberAgendaBloc>().refresh(),
    ];
    try {
      final shopBloc = context.read<BarberShopBloc>();
      final shopState = shopBloc.state;
      if (shopState is BarberShopLoaded) {
        tasks.add(shopBloc.refresh(shopState.profile.ownerId));
      }
    } catch (_) {
      // Isolated test fallback.
    }
    await Future.wait(tasks);
  }

  void _saveClientNote(
    BuildContext context, {
    required String clientKey,
    required String note,
  }) {
    final shopState = context.read<BarberShopBloc>().state;
    if (shopState is! BarberShopLoaded) return;

    final updatedNotes = Map<String, String>.from(shopState.profile.clientNotes);
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      updatedNotes.remove(clientKey);
    } else {
      updatedNotes[clientKey] = trimmed;
    }

    context.read<BarberShopBloc>().add(
      SaveBarberShopEvent(
        shopState.profile.copyWith(clientNotes: updatedNotes),
        successMessage: 'Anotação do cliente salva!',
      ),
    );
  }

  Future<void> _openClientDetails(
    BuildContext context,
    BarberClientSummary client,
    String shopName,
  ) async {
    final savedNote = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ClientDetailSheet(
        client: client,
        shopName: shopName,
      ),
    );
    if (savedNote != null && context.mounted) {
      _saveClientNote(
        context,
        clientKey: client.key,
        note: savedNote,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.darkNavy,
        foregroundColor: AppColors.white,
        title: const Text(
          'Meus Clientes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<BarberShopBloc, BarberShopState>(
        builder: (context, shopState) {
          final clientNotes = shopState is BarberShopLoaded
              ? shopState.profile.clientNotes
              : const <String, String>{};
          final shopName = shopState is BarberShopLoaded
              ? shopState.profile.name
              : 'Barbearia';

          return BlocBuilder<BarberAgendaBloc, BarberAgendaState>(
            builder: (context, agendaState) {
              if (agendaState is BarberAgendaError) {
                return AppRefreshIndicator(
                  onRefresh: () => _onRefresh(context),
                  child: ScrollableRefreshEmpty(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        agendaState.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textGray),
                      ),
                    ),
                  ),
                );
              }

              if (agendaState is! BarberAgendaLoaded) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryOrange,
                  ),
                );
              }

              final allClients = BarberClientsCalculator.buildClients(
                agendaState.allAppointments,
                clientNotes: clientNotes,
              );
              final filteredClients = BarberClientsCalculator.buildClients(
                agendaState.allAppointments,
                clientNotes: clientNotes,
                query: _query,
                sort: _sort,
              );
              final recurringCount =
                  allClients.where((c) => c.totalVisits >= 2).length;
              final totalRevenue = allClients.fold<double>(
                0.0,
                (sum, c) => sum + c.totalSpent,
              );

              final isDesktop = ResponsiveLayout.isDesktopWeb(context);

              return WebContentContainer(
                maxWidth: 1120,
                desktopPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _HeaderMetricCard(
                                  label: 'Clientes',
                                  value: '${allClients.length}',
                                  icon: Icons.people_outline_rounded,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _HeaderMetricCard(
                                  label: 'Recorrentes',
                                  value: '$recurringCount',
                                  icon: Icons.repeat_rounded,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _HeaderMetricCard(
                                  label: 'Total',
                                  value:
                                      'R\$ ${totalRevenue.toStringAsFixed(0)}',
                                  icon: Icons.payments_outlined,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          if (isDesktop)
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    style: TextStyle(
                                      color: palette.textPrimary,
                                    ),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Buscar por nome, telefone ou anotação...',
                                      prefixIcon: Icon(
                                        Icons.search_rounded,
                                        color: palette.textSecondary,
                                      ),
                                      suffixIcon: _query.isNotEmpty
                                          ? IconButton(
                                              onPressed: () =>
                                                  _searchController.clear(),
                                              icon: Icon(
                                                Icons.close,
                                                size: 18,
                                                color: palette.textSecondary,
                                              ),
                                            )
                                          : null,
                                      filled: true,
                                      fillColor: palette.surface,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 12,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: palette.border,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: palette.border,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                ...BarberClientsSort.values.map((option) {
                                  final selected = _sort == option;
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: ChoiceChip(
                                      label: Text(option.label),
                                      selected: selected,
                                      selectedColor: AppColors.primaryOrange,
                                      labelStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: selected
                                            ? AppColors.white
                                            : palette.textPrimary,
                                      ),
                                      backgroundColor: palette.surface,
                                      side: BorderSide(color: palette.border),
                                      onSelected: (_) =>
                                          setState(() => _sort = option),
                                    ),
                                  );
                                }),
                              ],
                            )
                          else ...[
                            TextField(
                              controller: _searchController,
                              style: TextStyle(color: palette.textPrimary),
                              decoration: InputDecoration(
                                hintText:
                                    'Buscar por nome, telefone ou anotação...',
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: palette.textSecondary,
                                ),
                                suffixIcon: _query.isNotEmpty
                                    ? IconButton(
                                        onPressed: () =>
                                            _searchController.clear(),
                                        icon: Icon(
                                          Icons.close,
                                          size: 18,
                                          color: palette.textSecondary,
                                        ),
                                      )
                                    : null,
                                filled: true,
                                fillColor: palette.surface,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: palette.border),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: palette.border),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: BarberClientsSort.values.map((option) {
                                final selected = _sort == option;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(option.label),
                                    selected: selected,
                                    selectedColor: AppColors.primaryOrange,
                                    labelStyle: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? AppColors.white
                                          : palette.textPrimary,
                                    ),
                                    backgroundColor: palette.surface,
                                    side: BorderSide(color: palette.border),
                                    onSelected: (_) =>
                                        setState(() => _sort = option),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  Expanded(
                    child: AppRefreshIndicator(
                      onRefresh: () => _onRefresh(context),
                      child: filteredClients.isEmpty
                          ? ScrollableRefreshEmpty(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.people_outline_rounded,
                                      size: 48,
                                      color: AppColors.textGray,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      allClients.isEmpty
                                          ? 'Nenhum cliente registrado ainda'
                                          : 'Nenhum cliente encontrado para "$_query"',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      allClients.isEmpty
                                          ? 'Os clientes aparecerão aqui automaticamente conforme fizerem agendamentos.'
                                          : 'Tente buscar por outro nome ou limpe o filtro.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : isDesktop
                          ? LayoutBuilder(
                              builder: (context, constraints) {
                                final cardWidth =
                                    (constraints.maxWidth - 40 - 16) / 2;
                                return SingleChildScrollView(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    8,
                                    20,
                                    32,
                                  ),
                                  child: Wrap(
                                    spacing: 16,
                                    runSpacing: 14,
                                    children: filteredClients.map((client) {
                                      return SizedBox(
                                        width: cardWidth.clamp(320, 540),
                                        child: _ClientCard(
                                          client: client,
                                          onTap: () => _openClientDetails(
                                            context,
                                            client,
                                            shopName,
                                          ),
                                          onWhatsApp: client.phone.isEmpty
                                              ? null
                                              : () =>
                                                    ExternalLauncher.openWhatsApp(
                                                      context,
                                                      phoneNumber: client.phone,
                                                      message:
                                                          'Olá ${client.name}! Tudo bem? Aqui é da $shopName.',
                                                    ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                );
                              },
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                              itemCount: filteredClients.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final client = filteredClients[index];
                                return _ClientCard(
                                  client: client,
                                  onTap: () => _openClientDetails(
                                    context,
                                    client,
                                    shopName,
                                  ),
                                  onWhatsApp: client.phone.isEmpty
                                      ? null
                                      : () => ExternalLauncher.openWhatsApp(
                                            context,
                                            phoneNumber: client.phone,
                                            message:
                                                'Olá ${client.name}! Aqui é da $shopName.',
                                          ),
                                );
                              },
                            ),
                    ),
                  ),
                ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _HeaderMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _HeaderMetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: palette.brandOrange),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ClientCard extends StatelessWidget {
  final BarberClientSummary client;
  final VoidCallback onTap;
  final VoidCallback? onWhatsApp;

  const _ClientCard({
    required this.client,
    required this.onTap,
    this.onWhatsApp,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: palette.brandPurple.withValues(alpha: 0.16),
                    child: Text(
                      client.initials,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: palette.brandPurple,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                client.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                            if (client.isVip) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryOrange
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'VIP',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: palette.brandOrange,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${client.totalVisits} ${client.totalVisits == 1 ? 'visita' : 'visitas'} • ${client.formattedTotalSpent}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          'Último: ${client.lastServiceSummary} (${client.formattedLastVisit})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onWhatsApp != null)
                    IconButton(
                      tooltip: 'WhatsApp',
                      onPressed: onWhatsApp,
                      icon: AppIcons.whatsapp(size: 24),
                    ),
                ],
              ),
              if (client.note.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.sticky_note_2_outlined,
                        size: 14,
                        color: AppColors.primaryOrange,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          client.note,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ClientDetailSheet extends StatefulWidget {
  final BarberClientSummary client;
  final String shopName;

  const _ClientDetailSheet({
    required this.client,
    required this.shopName,
  });

  @override
  State<_ClientDetailSheet> createState() => _ClientDetailSheetState();
}

class _ClientDetailSheetState extends State<_ClientDetailSheet> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.client.note);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final client = widget.client;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: palette.brandPurple.withValues(alpha: 0.16),
                    child: Text(
                      client.initials,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: palette.brandPurple,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                client.name,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                            if (client.isVip) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryOrange
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'VIP',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: palette.brandOrange,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          client.phone.isNotEmpty
                              ? client.phone
                              : 'Telefone não informado',
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (client.phone.isNotEmpty)
                    IconButton(
                      tooltip: 'Abrir WhatsApp',
                      onPressed: () {
                        ExternalLauncher.openWhatsApp(
                          context,
                          phoneNumber: client.phone,
                          message:
                              'Olá ${client.name}! Aqui é da ${widget.shopName}.',
                        );
                      },
                      icon: AppIcons.whatsapp(size: 24),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _DetailStatTile(
                      label: 'Visitas',
                      value: '${client.totalVisits}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DetailStatTile(
                      label: 'Total gasto',
                      value: client.formattedTotalSpent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DetailStatTile(
                      label: 'Última visita',
                      value: client.formattedLastVisit,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Anotações internas do barbeiro',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 3,
                maxLength: 240,
                style: TextStyle(color: palette.textPrimary),
                decoration: InputDecoration(
                  hintText:
                      'Ex: Prefere degradê navalhado na 0, barba alinhada...',
                  filled: true,
                  fillColor: palette.surfaceElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              CustomButton(
                text: 'Salvar anotação',
                onPressed: () => Navigator.pop(context, _noteController.text),
              ),
              const SizedBox(height: 20),
              Text(
                'Histórico (${client.appointments.length})',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ...client.appointments.take(10).map(
                (appt) => _AppointmentHistoryTile(appointment: appt),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailStatTile extends StatelessWidget {
  final String label;
  final String value;

  const _DetailStatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _AppointmentHistoryTile extends StatelessWidget {
  final AppointmentEntity appointment;

  const _AppointmentHistoryTile({required this.appointment});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isCancelled = appointment.status == BookingStatus.cancelled;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.servicesSummary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color:
                        isCancelled ? palette.textMuted : palette.textPrimary,
                    decoration:
                        isCancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${appointment.formattedDate} às ${appointment.scheduledTime} • ${appointment.status.label}',
                  style: TextStyle(
                    fontSize: 11,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            appointment.formattedPrice,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: isCancelled ? palette.textMuted : palette.brandOrange,
            ),
          ),
        ],
      ),
    );
  }
}
