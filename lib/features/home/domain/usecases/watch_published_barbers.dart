import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/domain/repositories/home_barbers_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class WatchPublishedBarbers {
  final HomeBarbersRepository _repository;

  WatchPublishedBarbers(this._repository);

  Stream<List<BarberShop>> call() {
    return _repository.watchPublishedBarbers();
  }
}
