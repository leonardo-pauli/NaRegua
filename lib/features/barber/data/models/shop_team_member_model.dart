import 'package:barber_flow/features/barber/domain/entities/shop_team_member_entity.dart';

class ShopTeamMemberModel extends ShopTeamMemberEntity {
  const ShopTeamMemberModel({
    required super.id,
    required super.name,
    required super.role,
    super.rating,
    super.imageUrl,
    super.isActive,
    super.commissionPercent,
  });

  factory ShopTeamMemberModel.fromEntity(ShopTeamMemberEntity entity) {
    return ShopTeamMemberModel(
      id: entity.id,
      name: entity.name,
      role: entity.role,
      rating: entity.rating,
      imageUrl: entity.imageUrl,
      isActive: entity.isActive,
      commissionPercent: entity.commissionPercent,
    );
  }

  static ShopTeamMemberEntity entityFromMap(Map<String, dynamic> map) {
    final rawCommission = (map['commissionPercent'] as num?)?.toDouble();
    final commission =
        rawCommission != null ? rawCommission.clamp(0.0, 100.0) : 50.0;
    return ShopTeamMemberEntity(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      role: map['role'] as String? ?? 'Barbeiro',
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
      imageUrl: map['imageUrl'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? true,
      commissionPercent: commission,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name.trim(),
      'role': role.trim(),
      'rating': rating,
      'imageUrl': imageUrl.trim(),
      'isActive': isActive,
      'commissionPercent': commissionPercent.clamp(0.0, 100.0),
    };
  }
}
