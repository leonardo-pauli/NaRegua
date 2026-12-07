import 'package:barber_flow/core/constants/app_constants.dart';
import 'package:barber_flow/core/error/exceptions.dart';
import 'package:barber_flow/features/barber/data/models/appointment_model.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

abstract class AppointmentRemoteDataSource {
  Stream<List<AppointmentModel>> watchBarberAppointments(String barberShopId);
  Future<void> createAppointment(AppointmentModel appointment);
  Future<void> updateAppointmentStatus({
    required String appointmentId,
    required BookingStatus status,
  });
}

@LazySingleton(as: AppointmentRemoteDataSource)
class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
  final FirebaseFirestore _firestore;

  AppointmentRemoteDataSourceImpl(this._firestore);

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(AppConstants.appointmentsCollection);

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
  Future<void> createAppointment(AppointmentModel appointment) async {
    try {
      final docRef = appointment.id.isNotEmpty
          ? _collection.doc(appointment.id)
          : _collection.doc();
      final data = appointment.toMap()
        ..['id'] = docRef.id
        ..['createdAt'] = FieldValue.serverTimestamp()
        ..['updatedAt'] = FieldValue.serverTimestamp();

      await docRef.set(data);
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
      await _collection.doc(appointmentId).update({
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw ServerException(
        e.message ?? 'Erro ao atualizar status do agendamento',
      );
    } catch (e) {
      throw ServerException('Erro ao atualizar status do agendamento: $e');
    }
  }
}
