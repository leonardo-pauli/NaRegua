import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

enum BarberClientsSort {
  recent('Recentes'),
  mostVisits('Mais visitas'),
  highestSpent('Maior gasto');

  final String label;
  const BarberClientsSort(this.label);
}

class BarberClientSummary {
  final String key;
  final String name;
  final String phone;
  final int totalVisits;
  final int cancelledVisits;
  final double totalSpent;
  final DateTime? lastVisitDate;
  final String lastServiceSummary;
  final List<AppointmentEntity> appointments;
  final String note;

  const BarberClientSummary({
    required this.key,
    required this.name,
    required this.phone,
    required this.totalVisits,
    required this.cancelledVisits,
    required this.totalSpent,
    required this.lastVisitDate,
    required this.lastServiceSummary,
    required this.appointments,
    this.note = '',
  });

  bool get isVip => totalVisits >= 3;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get formattedTotalSpent =>
      'R\$ ${totalSpent.toStringAsFixed(2).replaceAll('.', ',')}';

  String get formattedLastVisit {
    final date = lastVisitDate;
    if (date == null) return 'Sem visitas';
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }
}

class BarberClientsCalculator {
  static String keyForAppointment(AppointmentEntity appointment) {
    final clientId = appointment.clientId.trim();
    if (clientId.isNotEmpty && !clientId.startsWith('manual')) {
      return 'uid_$clientId';
    }
    final phoneDigits = appointment.clientPhone.replaceAll(RegExp(r'\D'), '');
    if (phoneDigits.length >= 8) {
      return 'phone_$phoneDigits';
    }
    final normalizedName = appointment.clientName.trim().toLowerCase();
    return 'name_${normalizedName.isEmpty ? appointment.id : normalizedName}';
  }

  static List<BarberClientSummary> buildClients(
    List<AppointmentEntity> appointments, {
    Map<String, String> clientNotes = const {},
    String query = '',
    BarberClientsSort sort = BarberClientsSort.recent,
  }) {
    final grouped = <String, List<AppointmentEntity>>{};
    for (final appointment in appointments) {
      final key = keyForAppointment(appointment);
      grouped.putIfAbsent(key, () => <AppointmentEntity>[]).add(appointment);
    }

    final summaries = <BarberClientSummary>[];
    grouped.forEach((key, list) {
      final sorted = List<AppointmentEntity>.from(list)
        ..sort(
          (a, b) => b.scheduledStartDateTime.compareTo(a.scheduledStartDateTime),
        );

      final nonCancelled = sorted
          .where(
            (a) =>
                a.status != BookingStatus.cancelled &&
                a.status != BookingStatus.noShow,
          )
          .toList();
      final cancelledCount = sorted.length - nonCancelled.length;

      final latestNonCancelled =
          nonCancelled.isNotEmpty ? nonCancelled.first : null;
      final latestAny = sorted.first;

      final resolvedName = sorted
          .map((a) => a.clientName.trim())
          .firstWhere((n) => n.isNotEmpty, orElse: () => 'Cliente');
      final resolvedPhone = sorted
          .map((a) => a.clientPhone.trim())
          .firstWhere((p) => p.isNotEmpty, orElse: () => '');

      final totalSpent = nonCancelled.fold<double>(
        0.0,
        (sum, a) => sum + a.totalPrice,
      );

      summaries.add(
        BarberClientSummary(
          key: key,
          name: resolvedName,
          phone: resolvedPhone,
          totalVisits: nonCancelled.length,
          cancelledVisits: cancelledCount,
          totalSpent: totalSpent,
          lastVisitDate:
              latestNonCancelled?.scheduledDate ?? latestAny.scheduledDate,
          lastServiceSummary: latestNonCancelled?.servicesSummary ??
              latestAny.servicesSummary,
          appointments: sorted,
          note: (clientNotes[key] ?? '').trim(),
        ),
      );
    });

    final normalizedQuery = query.trim().toLowerCase();
    final filtered = normalizedQuery.isEmpty
        ? summaries
        : summaries.where((c) {
            return c.name.toLowerCase().contains(normalizedQuery) ||
                c.phone.toLowerCase().contains(normalizedQuery) ||
                c.lastServiceSummary.toLowerCase().contains(normalizedQuery) ||
                c.note.toLowerCase().contains(normalizedQuery);
          }).toList();

    filtered.sort((a, b) {
      return switch (sort) {
        BarberClientsSort.recent => (b.lastVisitDate ?? DateTime(1970))
            .compareTo(a.lastVisitDate ?? DateTime(1970)),
        BarberClientsSort.mostVisits => b.totalVisits.compareTo(a.totalVisits),
        BarberClientsSort.highestSpent => b.totalSpent.compareTo(a.totalSpent),
      };
    });

    return filtered;
  }
}
