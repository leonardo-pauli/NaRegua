import 'package:flutter/material.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_card.dart';
import 'package:barber_flow/features/home/presentation/widgets/explore_featured_carousel.dart';
import 'package:barber_flow/features/home/presentation/widgets/filter_overlay.dart';

class ExploreBarbersPage extends StatefulWidget {
  const ExploreBarbersPage({super.key});

  @override
  State<ExploreBarbersPage> createState() => _ExploreBarbersPageState();
}

class _ExploreBarbersPageState extends State<ExploreBarbersPage> {
  final List<String> categories = [
    'Todos os serviços',
    'Corte básico',
    'Coloração',
    'Tratamento',
  ];
  String selectedCategory = 'Todos os serviços';

  static const _barbers = [
    {
      'name': 'Barbearia Vintage Club - Corte & Barba',
      'address': 'Pinheiros, São Paulo',
      'distance': '1.5 km',
      'rating': 4.8,
      'image':
          'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?q=80&w=150&auto=format&fit=crop',
    },
    {
      'name': 'Barbearia Dapper - Estilo Masculino',
      'address': 'Vila Mariana, São Paulo',
      'distance': '2.1 km',
      'rating': 5.0,
      'image':
          'https://images.unsplash.com/photo-1622286342621-4bd786c2447c?q=80&w=150&auto=format&fit=crop',
    },
    {
      'name': 'Barbearia Cavalera - Cabelo & Navalha',
      'address': 'Moema, São Paulo',
      'distance': '3.4 km',
      'rating': 4.7,
      'image':
          'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?q=80&w=150&auto=format&fit=crop',
    },
    {
      'name': 'Barbearia Alana - Corte & Spa',
      'address': 'Brooklin, São Paulo',
      'distance': '4.0 km',
      'rating': 4.6,
      'image':
          'https://images.unsplash.com/photo-1585747860715-2ba37e788b70?q=80&w=150&auto=format&fit=crop',
    },
    {
      'name': 'Hercha Barbershop - Estilo & Barba',
      'address': 'Itaim Bibi, São Paulo',
      'distance': '4.5 km',
      'rating': 5.0,
      'image':
          'https://images.unsplash.com/photo-1534723452862-4c874018d66d?q=80&w=150&auto=format&fit=crop',
    },
  ];

  @override
  Widget build(BuildContext context) {
    const primaryColor = AppColors.darkNavy;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Explorar Barbearias',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const ExploreFeaturedCarousel(),
            const SizedBox(height: 24),
            _buildSearchBar(context, primaryColor),
            const SizedBox(height: 24),
            _buildCategories(),
            const SizedBox(height: 24),
            _buildBarbersList(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, Color primaryColor) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const TextField(
              decoration: InputDecoration(
                hintText: 'Buscar barbeiros, serviços...',
                hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: () => FilterOverlay.show(context),
          child: Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.tune, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          final isSelected = selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedCategory = category;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.darkNavy.withValues(alpha: 0.1)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? AppColors.darkNavy : Colors.transparent,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? AppColors.darkNavy : Colors.grey[500],
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBarbersList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _barbers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 20),
      itemBuilder: (context, index) {
        final barber = _barbers[index];
        return BarberCard(
          name: barber['name'] as String,
          address: barber['address'] as String,
          rating: barber['rating'] as double,
          distance: barber['distance'] as String,
          imageUrl: barber['image'] as String,
        );
      },
    );
  }
}
