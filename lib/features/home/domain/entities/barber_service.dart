class BarberService {
  final String id;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final String imageUrl;

  const BarberService({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.durationMinutes = 30,
    required this.imageUrl,
  });

  String get formattedDuration {
    if (durationMinutes < 60) return '$durationMinutes min';
    final hours = durationMinutes ~/ 60;
    final mins = durationMinutes % 60;
    return mins == 0 ? '${hours}h' : '${hours}h ${mins}min';
  }
}
