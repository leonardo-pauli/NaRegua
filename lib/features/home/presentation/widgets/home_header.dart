import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF322C5C);

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final userName = state is AuthSuccess ? state.user.name : 'Joe Samanta';
        final userAvatar = (state is AuthSuccess && state.user.photoUrl != null)
            ? CachedNetworkImageProvider(state.user.photoUrl!)
            : const CachedNetworkImageProvider(
                'https://i.pravatar.cc/150?img=11',
              );

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Yogyakarta',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
            CircleAvatar(
              radius: 24,
              backgroundImage: userAvatar as ImageProvider,
              backgroundColor: Colors.transparent,
              onBackgroundImageError: (_, _) {},
            ),
          ],
        );
      },
    );
  }
}
