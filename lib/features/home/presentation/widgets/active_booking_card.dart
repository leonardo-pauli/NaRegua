import 'package:flutter/material.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

class ActiveBookingCard extends StatelessWidget {
  final BookingEntity activeBooking;

  const ActiveBookingCard({super.key, required this.activeBooking});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF322C5C);

    final months = [
      'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
    ];
    final date = activeBooking.selectedDate!;
    final monthName = months[date.month - 1];

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/my_bookings');
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Opacity(
                  opacity: 0.05,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                    ),
                    itemCount: 24,
                    itemBuilder: (context, index) {
                      final icons = [Icons.content_cut, Icons.brush, Icons.air, Icons.face];
                      return Icon(icons[index % icons.length], color: Colors.white, size: 24);
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activeBooking.barberShop.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.location_on, color: Colors.grey[400], size: 16),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    activeBooking.barberShop.address,
                                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          const Icon(Icons.place, color: Colors.blue, size: 28),
                          const SizedBox(height: 4),
                          Text('Mapa', style: TextStyle(color: Colors.grey[300], fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Horário marcado', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.calendar_month, color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                '${date.day} $monthName, ${activeBooking.selectedTime}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Tempo estimado', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                          const SizedBox(height: 4),
                          const Text('Estimado', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
