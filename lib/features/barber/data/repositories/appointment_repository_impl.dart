import 'package:barber_flow/core/error/exceptions.dart';
import 'package:barber_flow/core/error/failures.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/data/datasources/appointment_remote_datasource.dart';
import 'package:barber_flow/features/barber/data/models/appointment_model.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AppointmentRepository)
class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppointmentRemoteDataSource _remoteDataSource;

  AppointmentRepositoryImpl(this._remoteDataSource);

  @override
  Stream<List<AppointmentEntity>> watchBarberAppointments(String barberShopId) {
    return _remoteDataSource.watchBarberAppointments(barberShopId);
  }

  @override
  Stream<List<AppointmentEntity>> watchOccupiedSlots(String barberShopId) {
    return _remoteDataSource.watchOccupiedSlots(barberShopId);
  }

  @override
  Stream<List<AppointmentEntity>> watchClientAppointments(String clientId) {
    return _remoteDataSource.watchClientAppointments(clientId);
  }

  @override
  FutureEither<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  }) async {
    try {
      await _remoteDataSource.rescheduleAppointment(
        appointmentId: appointmentId,
        newDate: newDate,
        newTime: newTime,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Erro inesperado: $e'));
    }
  }

  @override
  FutureEither<void> createAppointment(AppointmentEntity appointment) async {
    try {
      final model = AppointmentModel.fromEntity(appointment);
      await _remoteDataSource.createAppointment(model);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Erro inesperado: $e'));
    }
  }

  @override
  FutureEither<void> updateAppointmentStatus({
    required String appointmentId,
    required BookingStatus status,
  }) async {
    try {
      await _remoteDataSource.updateAppointmentStatus(
        appointmentId: appointmentId,
        status: status,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Erro inesperado: $e'));
    }
  }
}
