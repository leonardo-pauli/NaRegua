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
        final userName =
            state is AuthSuccess ? state.user.displayName : 'Olá, visitante';
        final photoUrl = (state is AuthSuccess &&
                state.user.photoUrl != null &&
                state.user.photoUrl!.isNotEmpty)
            ? state.user.photoUrl!
            : null;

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
                      'São Paulo, SP',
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
              backgroundColor: const Color(0xFFF3F4F6),
              backgroundImage:
                  photoUrl != null ? CachedNetworkImageProvider(photoUrl) : null,
              child: photoUrl == null
                  ? const Icon(
                      Icons.person,
                      color: primaryColor,
                      size: 26,
                    )
                  : null,
            ),
          ],
        );
      },
    );
  }
}
