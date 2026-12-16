import 'package:barber_flow/core/constants/app_constants.dart';
import 'package:barber_flow/core/error/exceptions.dart';
import 'package:barber_flow/features/barber/data/models/appointment_model.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/domain/utils/slot_availability.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

abstract class AppointmentRemoteDataSource {
  Stream<List<AppointmentModel>> watchBarberAppointments(String barberShopId);
  Stream<List<AppointmentModel>> watchOccupiedSlots(String barberShopId);
  Stream<List<AppointmentModel>> watchClientAppointments(String clientId);
  Future<void> createAppointment(AppointmentModel appointment);
  Future<void> updateAppointmentStatus({
    required String appointmentId,
    required BookingStatus status,
  });
  Future<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  });
}

@LazySingleton(as: AppointmentRemoteDataSource)
class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
  final FirebaseFirestore _firestore;

  AppointmentRemoteDataSourceImpl(this._firestore);

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(AppConstants.appointmentsCollection);

  CollectionReference<Map<String, dynamic>> _occupiedSlotsCollection(
    String barberShopId,
  ) => _firestore
      .collection(AppConstants.barbersCollection)
      .doc(barberShopId)
      .collection('occupiedSlots');

  CollectionReference<Map<String, dynamic>> _slotLocksCollection(
    String barberShopId,
  ) => _firestore
      .collection(AppConstants.barbersCollection)
      .doc(barberShopId)
      .collection('slotLocks');

  static String formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Deterministic slot lock document ID for atomic anti-overbooking.
  static String buildSlotLockId({
    required String dateKey,
    required String scheduledTime,
    required String professionalName,
    required bool isSoloBarber,
  }) {
    final cleanTime = scheduledTime.trim().replaceAll(':', '');
    final profPart = isSoloBarber
        ? 'solo'
        : professionalName
              .trim()
              .toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final safeProf = profPart.isEmpty ? 'any' : profPart;
    return '${dateKey}_${cleanTime}_$safeProf';
  }

  /// Builds a privacy-safe public slot mirror (contains ZERO client PII).
  static Map<String, dynamic> buildOccupiedSlotMap({
    required String appointmentId,
    required String barberShopId,
    required String dateKey,
    required String scheduledTime,
    required int totalDurationMinutes,
    required String professionalName,
    required BookingStatus status,
  }) {
    return {
      'appointmentId': appointmentId,
      'barberShopId': barberShopId,
      'scheduledDate': dateKey,
      'scheduledTime': scheduledTime.trim(),
      'totalDurationMinutes': totalDurationMinutes,
      'professionalName': professionalName.trim(),
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Converts a public `occupiedSlots` document back into an [AppointmentModel]
  /// containing only scheduling fields (no client PII).
  static AppointmentModel occupiedSlotToAppointment(
    Map<String, dynamic> map, {
    required String documentId,
    required String barberShopId,
  }) {
    final statusName = map['status'] as String? ?? 'confirmed';
    final status = BookingStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => BookingStatus.confirmed,
    );
    final rawDate = map['scheduledDate'] as String? ?? '';
    final parsed = DateTime.tryParse(rawDate);
    final now = DateTime.now();
    final date = parsed != null
        ? DateTime(parsed.year, parsed.month, parsed.day)
        : DateTime(now.year, now.month, now.day);

    return AppointmentModel(
      id: (map['appointmentId'] as String?) ?? documentId,
      barberShopId: (map['barberShopId'] as String?) ?? barberShopId,
      barberShopName: '',
      clientId: '',
      clientName: '',
      servicesSummary: '',
      totalPrice: 0,
      totalDurationMinutes: (map['totalDurationMinutes'] as num?)?.toInt() ?? 30,
      scheduledDate: date,
      scheduledTime: map['scheduledTime'] as String? ?? '09:00',
      professionalName: map['professionalName'] as String? ?? '',
      status: status,
    );
  }

  @override
  Stream<List<AppointmentModel>> watchBarberAppointments(String barberShopId) {
    return _collection
        .where('barberShopId', isEqualTo: barberShopId)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map(
                (doc) =>
                    AppointmentModel.fromMap(doc.data(), documentId: doc.id),
              )
              .toList();
          items.sort((a, b) {
            final dateCmp = a.scheduledDate.compareTo(b.scheduledDate);
            if (dateCmp != 0) return dateCmp;
            return a.scheduledTime.compareTo(b.scheduledTime);
          });
          return items;
        });
  }

  @override
  Stream<List<AppointmentModel>> watchOccupiedSlots(String barberShopId) {
    return _occupiedSlotsCollection(barberShopId).snapshots().map((snapshot) {
      return snapshot.docs
          .map(
            (doc) => occupiedSlotToAppointment(
              doc.data(),
              documentId: doc.id,
              barberShopId: barberShopId,
            ),
          )
          .where((slot) => slot.isActive)
          .toList();
    });
  }

  @override
  Stream<List<AppointmentModel>> watchClientAppointments(String clientId) {
    return _collection
        .where('clientId', isEqualTo: clientId)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map(
                (doc) =>
                    AppointmentModel.fromMap(doc.data(), documentId: doc.id),
              )
              .toList();
          items.sort((a, b) {
            final dateCmp = b.scheduledDate.compareTo(a.scheduledDate);
            if (dateCmp != 0) return dateCmp;
            return b.scheduledTime.compareTo(a.scheduledTime);
          });
          return items;
        });
  }

  Future<({bool isSolo, List<String> teamNames})> _loadShopSchedulingConfig(
    String barberShopId,
  ) async {
    try {
      final snap = await _firestore
          .collection(AppConstants.barbersCollection)
          .doc(barberShopId)
          .get();
      final data = snap.data();
      if (data == null) return (isSolo: true, teamNames: const <String>[]);
      final isSolo = data['isSoloBarber'] as bool? ?? true;
      final rawTeam = data['team'];
      final names = <String>[];
      if (rawTeam is List) {
        for (final item in rawTeam.whereType<Map>()) {
          if (item['isActive'] == false) continue;
          final name = (item['name'] as String? ?? '').trim();
          if (name.isNotEmpty) names.add(name);
        }
      }
      return (isSolo: isSolo, teamNames: names);
    } catch (_) {
      return (isSolo: true, teamNames: const <String>[]);
    }
  }

  Future<void> _ensureNoSlotConflict({
    required String barberShopId,
    required DateTime date,
    required String startTime,
    required int durationMinutes,
    required String professionalName,
    required bool isSoloBarber,
    required List<String> teamNames,
    String? ignoreAppointmentId,
  }) async {
    final dateKey = formatDateKey(date);
    final daySlotsSnap = await _occupiedSlotsCollection(
      barberShopId,
    ).where('scheduledDate', isEqualTo: dateKey).get();

    final occupied = daySlotsSnap.docs
        .map(
          (d) => occupiedSlotToAppointment(
            d.data(),
            documentId: d.id,
            barberShopId: barberShopId,
          ),
        )
        .where((s) => s.isActive)
        .toList();

    final isAnyBarber =
        professionalName.trim().isEmpty ||
        professionalName.trim().toLowerCase() == 'primeiro disponível';

    final conflict = SlotAvailability.findConflict(
      date: date,
      startTime: startTime,
      durationMinutes: durationMinutes,
      appointments: occupied,
      isSoloBarber: isSoloBarber,
      professionalName: isAnyBarber ? null : professionalName,
      teamMemberNames: teamNames,
      ignoreAppointmentId: ignoreAppointmentId,
    );

    if (conflict != null) {
      throw const ServerException(
        'Este horário acabou de ser reservado. Por favor, escolha outro horário.',
      );
    }
  }

  @override
  Future<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  }) async {
    try {
      final docRef = _collection.doc(appointmentId);
      final existingSnap = await docRef.get();
      if (!existingSnap.exists || existingSnap.data() == null) {
        throw const ServerException('Agendamento não encontrado.');
      }

      final existing = AppointmentModel.fromMap(
        existingSnap.data()!,
        documentId: existingSnap.id,
      );
      final shopConfig = await _loadShopSchedulingConfig(existing.barberShopId);

      await _ensureNoSlotConflict(
        barberShopId: existing.barberShopId,
        date: newDate,
        startTime: newTime,
        durationMinutes: existing.totalDurationMinutes,
        professionalName: existing.professionalName,
        isSoloBarber: shopConfig.isSolo,
        teamNames: shopConfig.teamNames,
        ignoreAppointmentId: appointmentId,
      );

      final oldDateKey = formatDateKey(existing.scheduledDate);
      final newDateKey = formatDateKey(newDate);
      final oldLockId = buildSlotLockId(
        dateKey: oldDateKey,
        scheduledTime: existing.scheduledTime,
        professionalName: existing.professionalName,
        isSoloBarber: shopConfig.isSolo,
      );
      final newLockId = buildSlotLockId(
        dateKey: newDateKey,
        scheduledTime: newTime,
        professionalName: existing.professionalName,
        isSoloBarber: shopConfig.isSolo,
      );

      final occupiedRef = _occupiedSlotsCollection(
        existing.barberShopId,
      ).doc(appointmentId);
      final oldLockRef = _slotLocksCollection(
        existing.barberShopId,
      ).doc(oldLockId);
      final newLockRef = _slotLocksCollection(
        existing.barberShopId,
      ).doc(newLockId);

      final useAtomicLock =
          shopConfig.isSolo ||
          (existing.professionalName.trim().isNotEmpty &&
              existing.professionalName.trim().toLowerCase() !=
                  'primeiro disponível');

      await _firestore.runTransaction((transaction) async {
        if (useAtomicLock) {
          final newLockSnap = await transaction.get(newLockRef);
          if (newLockSnap.exists) {
            final lockData = newLockSnap.data();
            final holderId = lockData?['appointmentId'] as String?;
            final isActiveLock = lockData?['active'] == true;
            if (isActiveLock && holderId != null && holderId != appointmentId) {
              throw const ServerException(
                'Este horário acabou de ser reservado. Por favor, escolha outro horário.',
              );
            }
          }

          if (oldLockId != newLockId) {
            final oldLockSnap = await transaction.get(oldLockRef);
            if (oldLockSnap.exists &&
                oldLockSnap.data()?['appointmentId'] == appointmentId) {
              transaction.delete(oldLockRef);
            }
          }
        }

        transaction.update(docRef, {
          'scheduledDate': newDateKey,
          'scheduledTime': newTime.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        transaction.set(
          occupiedRef,
          buildOccupiedSlotMap(
            appointmentId: appointmentId,
            barberShopId: existing.barberShopId,
            dateKey: newDateKey,
            scheduledTime: newTime,
            totalDurationMinutes: existing.totalDurationMinutes,
            professionalName: existing.professionalName,
            status: existing.status,
          ),
        );

        if (useAtomicLock) {
          transaction.set(newLockRef, {
            'appointmentId': appointmentId,
            'active': true,
            'scheduledDate': newDateKey,
            'scheduledTime': newTime.trim(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      });
    } on ServerException {
      rethrow;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Erro ao remarcar agendamento');
    } catch (e) {
      throw ServerException('Erro ao remarcar agendamento: $e');
    }
  }

  @override
  Future<void> createAppointment(AppointmentModel appointment) async {
    try {
      final docRef = appointment.id.isNotEmpty
          ? _collection.doc(appointment.id)
          : _collection.doc();
      final shopConfig = await _loadShopSchedulingConfig(
        appointment.barberShopId,
      );

      await _ensureNoSlotConflict(
        barberShopId: appointment.barberShopId,
        date: appointment.scheduledDate,
        startTime: appointment.scheduledTime,
        durationMinutes: appointment.totalDurationMinutes,
        professionalName: appointment.professionalName,
        isSoloBarber: shopConfig.isSolo,
        teamNames: shopConfig.teamNames,
      );

      final dateKey = formatDateKey(appointment.scheduledDate);
      final lockId = buildSlotLockId(
        dateKey: dateKey,
        scheduledTime: appointment.scheduledTime,
        professionalName: appointment.professionalName,
        isSoloBarber: shopConfig.isSolo,
      );

      final data = appointment.toMap()
        ..['id'] = docRef.id
        ..['createdAt'] = FieldValue.serverTimestamp()
        ..['updatedAt'] = FieldValue.serverTimestamp();

      final occupiedRef = _occupiedSlotsCollection(
        appointment.barberShopId,
      ).doc(docRef.id);
      final lockRef = _slotLocksCollection(
        appointment.barberShopId,
      ).doc(lockId);

      final useAtomicLock =
          shopConfig.isSolo ||
          (appointment.professionalName.trim().isNotEmpty &&
              appointment.professionalName.trim().toLowerCase() !=
                  'primeiro disponível');

      await _firestore.runTransaction((transaction) async {
        if (useAtomicLock) {
          final lockSnap = await transaction.get(lockRef);
          if (lockSnap.exists &&
              lockSnap.data()?['active'] == true &&
              lockSnap.data()?['appointmentId'] != docRef.id) {
            throw const ServerException(
              'Este horário acabou de ser reservado. Por favor, escolha outro horário.',
            );
          }
        }

        transaction.set(docRef, data);
        transaction.set(
          occupiedRef,
          buildOccupiedSlotMap(
            appointmentId: docRef.id,
            barberShopId: appointment.barberShopId,
            dateKey: dateKey,
            scheduledTime: appointment.scheduledTime,
            totalDurationMinutes: appointment.totalDurationMinutes,
            professionalName: appointment.professionalName,
            status: appointment.status,
          ),
        );

        if (useAtomicLock) {
          transaction.set(lockRef, {
            'appointmentId': docRef.id,
            'active': true,
            'scheduledDate': dateKey,
            'scheduledTime': appointment.scheduledTime.trim(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      });
    } on ServerException {
      rethrow;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Erro ao salvar agendamento');
    } catch (e) {
      throw ServerException('Erro ao salvar agendamento: $e');
    }
  }

  @override
  Future<void> updateAppointmentStatus({
    required String appointmentId,
    required BookingStatus status,
  }) async {
    try {
      final docRef = _collection.doc(appointmentId);
      final existingSnap = await docRef.get();
      final batch = _firestore.batch();

      batch.update(docRef, {
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (existingSnap.exists && existingSnap.data() != null) {
        final existing = AppointmentModel.fromMap(
          existingSnap.data()!,
          documentId: existingSnap.id,
        );
        final occupiedRef = _occupiedSlotsCollection(
          existing.barberShopId,
        ).doc(appointmentId);

        if (status.isActive) {
          batch.set(
            occupiedRef,
            buildOccupiedSlotMap(
              appointmentId: appointmentId,
              barberShopId: existing.barberShopId,
              dateKey: formatDateKey(existing.scheduledDate),
              scheduledTime: existing.scheduledTime,
              totalDurationMinutes: existing.totalDurationMinutes,
              professionalName: existing.professionalName,
              status: status,
            ),
          );
        } else {
          batch.delete(occupiedRef);
          final shopConfig = await _loadShopSchedulingConfig(
            existing.barberShopId,
          );
          final lockId = buildSlotLockId(
            dateKey: formatDateKey(existing.scheduledDate),
            scheduledTime: existing.scheduledTime,
            professionalName: existing.professionalName,
            isSoloBarber: shopConfig.isSolo,
          );
          final lockRef = _slotLocksCollection(
            existing.barberShopId,
          ).doc(lockId);
          final lockSnap = await lockRef.get();
          if (lockSnap.exists &&
              lockSnap.data()?['appointmentId'] == appointmentId) {
            batch.delete(lockRef);
          }
        }
      }

      await batch.commit();
    } on FirebaseException catch (e) {
      throw ServerException(
        e.message ?? 'Erro ao atualizar status do agendamento',
      );
    } catch (e) {
      throw ServerException('Erro ao atualizar status do agendamento: $e');
    }
  }
}
