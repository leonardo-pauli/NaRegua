import 'package:equatable/equatable.dart';

class ShopServiceEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final String imageUrl;
  final bool isActive;

  const ShopServiceEntity({
    required this.id,
    required this.name,
    this.description = '',
    required this.price,
    this.durationMinutes = 30,
    this.imageUrl = '',
    this.isActive = true,
  });

  String get formattedPrice =>
      'R\$ ${price.toStringAsFixed(2).replaceAll('.', ',')}';

  String get formattedDuration {
    if (durationMinutes < 60) return '$durationMinutes min';
    final hours = durationMinutes ~/ 60;
    final mins = durationMinutes % 60;
    return mins == 0 ? '${hours}h' : '${hours}h ${mins}min';
  }

  ShopServiceEntity copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    int? durationMinutes,
    String? imageUrl,
    bool? isActive,
  }) {
    return ShopServiceEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    price,
    durationMinutes,
    imageUrl,
    isActive,
  ];
}
