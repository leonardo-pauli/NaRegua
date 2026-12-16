import 'package:barber_flow/core/constants/app_constants.dart';
import 'package:barber_flow/core/error/exceptions.dart';
import 'package:barber_flow/features/barber/data/models/barber_profile_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

abstract class BarberRemoteDataSource {
  Future<BarberProfileModel?> getMyBarberShop(String ownerId);
  Stream<BarberProfileModel?> watchMyBarberShop(String ownerId);
  Future<BarberProfileModel> saveBarberShop(BarberProfileModel profile);
  Future<BarberProfileModel> toggleShopOpenStatus({
    required String ownerId,
    required bool isOpen,
  });
}

@LazySingleton(as: BarberRemoteDataSource)
class BarberRemoteDataSourceImpl implements BarberRemoteDataSource {
  final FirebaseFirestore _firestore;

  BarberRemoteDataSourceImpl(this._firestore);

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(AppConstants.barbersCollection);

  @override
  Future<BarberProfileModel?> getMyBarberShop(String ownerId) async {
    try {
      final doc = await _collection.doc(ownerId).get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return BarberProfileModel.fromMap(doc.data()!, documentId: doc.id);
    } on FirebaseException catch (e) {
      throw ServerException(
        e.message ?? 'Erro ao carregar dados da barbearia',
      );
    } catch (e) {
      throw ServerException('Erro ao carregar dados da barbearia: $e');
    }
  }

  @override
  Stream<BarberProfileModel?> watchMyBarberShop(String ownerId) {
    return _collection.doc(ownerId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return BarberProfileModel.fromMap(doc.data()!, documentId: doc.id);
    });
  }

  @override
  Future<BarberProfileModel> saveBarberShop(BarberProfileModel profile) async {
    try {
      final docRef = _collection.doc(profile.ownerId);
      final existing = await docRef.get();
      final data = profile.toMap()
        ..['updatedAt'] = FieldValue.serverTimestamp();
      if (!existing.exists) {
        data['createdAt'] = FieldValue.serverTimestamp();
      }

      await docRef.set(data, SetOptions(merge: true));
      return profile;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Erro ao salvar barbearia');
    } catch (e) {
      throw ServerException('Erro ao salvar barbearia: $e');
    }
  }

  @override
  Future<BarberProfileModel> toggleShopOpenStatus({
    required String ownerId,
    required bool isOpen,
  }) async {
    try {
      final docRef = _collection.doc(ownerId);
      await docRef.set({
        'isOpen': isOpen,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final doc = await docRef.get();
      if (!doc.exists || doc.data() == null) {
        throw const ServerException('Barbearia não encontrada');
      }
      return BarberProfileModel.fromMap(doc.data()!, documentId: doc.id);
    } on ServerException {
      rethrow;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Erro ao atualizar status da barbearia');
    } catch (e) {
      throw ServerException('Erro ao atualizar status da barbearia: $e');
    }
  }
}
