import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';

class ShopServiceModel extends ShopServiceEntity {
  const ShopServiceModel({
    required super.id,
    required super.name,
    super.description,
    required super.price,
    super.durationMinutes,
    super.imageUrl,
    super.isActive,
  });

  factory ShopServiceModel.fromEntity(ShopServiceEntity entity) {
    return ShopServiceModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      price: entity.price,
      durationMinutes: entity.durationMinutes,
      imageUrl: entity.imageUrl,
      isActive: entity.isActive,
    );
  }

  static ShopServiceEntity entityFromMap(Map<String, dynamic> map) {
    return ShopServiceEntity(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 30,
      imageUrl: map['imageUrl'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name.trim(),
      'description': description.trim(),
      'price': price,
      'durationMinutes': durationMinutes,
      'imageUrl': imageUrl.trim(),
      'isActive': isActive,
    };
  }
}
