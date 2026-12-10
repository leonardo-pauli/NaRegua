import 'package:equatable/equatable.dart';

class ShopTeamMemberEntity extends Equatable {
  final String id;
  final String name;
  final String role;
  final double rating;
  final String imageUrl;
  final bool isActive;
  final double commissionPercent;

  const ShopTeamMemberEntity({
    required this.id,
    required this.name,
    required this.role,
    this.rating = 5.0,
    this.imageUrl = '',
    this.isActive = true,
    this.commissionPercent = 50.0,
  });

  String get formattedCommission {
    final rounded = commissionPercent == commissionPercent.roundToDouble()
        ? commissionPercent.toStringAsFixed(0)
        : commissionPercent.toStringAsFixed(1);
    return '$rounded%';
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'B';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  ShopTeamMemberEntity copyWith({
    String? id,
    String? name,
    String? role,
    double? rating,
    String? imageUrl,
    bool? isActive,
    double? commissionPercent,
  }) {
    return ShopTeamMemberEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      rating: rating ?? this.rating,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      commissionPercent: commissionPercent ?? this.commissionPercent,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    role,
    rating,
    imageUrl,
    isActive,
    commissionPercent,
  ];
}
