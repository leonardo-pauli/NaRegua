import 'package:barber_flow/core/error/exceptions.dart';
import 'package:barber_flow/core/error/failures.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/data/datasources/barber_remote_datasource.dart';
import 'package:barber_flow/features/barber/data/models/barber_profile_model.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: BarberRepository)
class BarberRepositoryImpl implements BarberRepository {
  final BarberRemoteDataSource _remoteDataSource;

  BarberRepositoryImpl(this._remoteDataSource);

  @override
  FutureEither<BarberProfileEntity?> getMyBarberShop(String ownerId) async {
    try {
      final result = await _remoteDataSource.getMyBarberShop(ownerId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Erro inesperado: $e'));
    }
  }

  @override
  Stream<BarberProfileEntity?> watchMyBarberShop(String ownerId) {
    return _remoteDataSource.watchMyBarberShop(ownerId);
  }

  @override
  FutureEither<BarberProfileEntity> saveBarberShop(
    BarberProfileEntity profile,
  ) async {
    try {
      final model = BarberProfileModel.fromEntity(profile);
      final saved = await _remoteDataSource.saveBarberShop(model);
      return Right(saved);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Erro inesperado: $e'));
    }
  }

  @override
  FutureEither<BarberProfileEntity> toggleShopOpenStatus({
    required String ownerId,
    required bool isOpen,
  }) async {
    try {
      final updated = await _remoteDataSource.toggleShopOpenStatus(
        ownerId: ownerId,
        isOpen: isOpen,
      );
      return Right(updated);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Erro inesperado: $e'));
    }
  }
}
