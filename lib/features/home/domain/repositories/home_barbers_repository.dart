import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';

abstract class HomeBarbersRepository {
  Stream<List<BarberShop>> watchPublishedBarbers();
}
