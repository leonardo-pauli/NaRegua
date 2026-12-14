import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/cubit/navigation_cubit.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/services/location_service.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomeHeader extends StatefulWidget {
  const HomeHeader({super.key});

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  @override
  void initState() {
    super.initState();
    LocationService.instance.fetchInitialLocationOnce();
  }

  Future<void> _openLocationPicker(BuildContext context) async {
    final controller = TextEditingController(
      text: LocationService.instance.displayLocation.value,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 20, 24, 20 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Sua localização',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final loc = await LocationService.instance
                            .requestAndFetchCurrentLocation();
                        if (!sheetContext.mounted) return;
                        Navigator.pop(sheetContext);
                        if (loc == null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Não foi possível acessar o GPS. Você pode digitar sua cidade abaixo.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.my_location_rounded, size: 18),
                      label: const Text('Usar GPS atual'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      labelText: 'Ou digite sua cidade / bairro',
                      hintText: 'Ex: Pinheiros, São Paulo',
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (val) {
                      LocationService.instance.setManualCity(val);
                      Navigator.pop(sheetContext);
                    },
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () {
                      LocationService.instance.setManualCity(controller.text);
                      Navigator.pop(sheetContext);
                    },
                    child: const Text('Salvar localização'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    controller.dispose();
  }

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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => _openLocationPicker(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: ValueListenableBuilder<String>(
                        valueListenable:
                            LocationService.instance.displayLocation,
                        builder: (context, locationLabel, _) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 16,
                                color: primaryColor,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  locationLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: Colors.grey[600],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              button: true,
              label: 'Abrir perfil',
              child: InkWell(
                onTap: () {
                  try {
                    context.read<NavigationCubit>().updateIndex(2);
                  } catch (_) {
                    Navigator.pushNamed(context, AppRouter.profile);
                  }
                },
                customBorder: const CircleBorder(),
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFFF3F4F6),
                  backgroundImage: photoUrl != null
                      ? CachedNetworkImageProvider(photoUrl)
                      : null,
                  onBackgroundImageError:
                      photoUrl != null ? (_, _) {} : null,
                  child: photoUrl == null
                      ? const Icon(
                          Icons.person,
                          color: primaryColor,
                          size: 26,
                        )
                      : null,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
