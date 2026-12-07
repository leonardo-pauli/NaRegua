import 'package:barber_flow/features/home/data/datasources/home_barbers_remote_datasource.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/domain/repositories/home_barbers_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: HomeBarbersRepository)
class HomeBarbersRepositoryImpl implements HomeBarbersRepository {
  final HomeBarbersRemoteDataSource _remoteDataSource;

  HomeBarbersRepositoryImpl(this._remoteDataSource);

  @override
  Stream<List<BarberShop>> watchPublishedBarbers() {
    return _remoteDataSource.watchPublishedBarbers();
  }
}
