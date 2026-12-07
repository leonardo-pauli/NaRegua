import 'package:barber_flow/core/constants/app_constants.dart';
import 'package:barber_flow/features/home/data/models/barber_shop_model.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

abstract class HomeBarbersRemoteDataSource {
  Stream<List<BarberShop>> watchPublishedBarbers();
}

@LazySingleton(as: HomeBarbersRemoteDataSource)
class HomeBarbersRemoteDataSourceImpl implements HomeBarbersRemoteDataSource {
  final FirebaseFirestore _firestore;

  HomeBarbersRemoteDataSourceImpl(this._firestore);

  @override
  Stream<List<BarberShop>> watchPublishedBarbers() {
    return _firestore
        .collection(AppConstants.barbersCollection)
        .where('onboardingCompleted', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final shops = snapshot.docs
              .map(
                (doc) => BarberShopModel.fromFirestoreMap(
                  doc.data(),
                  documentId: doc.id,
                ),
              )
              .toList();
          shops.sort((a, b) {
            if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
            return b.rating.compareTo(a.rating);
          });
          return shops;
        });
  }
}
