import 'package:flutter/material.dart';
import 'package:barber_flow/core/platform/app_haptics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/cubit/navigation_cubit.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/services/location_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/core/theme/theme_controller.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';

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
        final palette = sheetContext.palette;
        final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Material(
          color: palette.surface,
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
                  Text(
                    'Sua localização',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: palette.textPrimary,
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
                          AppToast.warning(
                            context,
                            'Não foi possível acessar o GPS. Você pode digitar sua cidade abaixo.',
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
    final palette = context.palette;
    final isDark = context.isDarkMode;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final userName =
            state is AuthSuccess ? state.user.displayName : 'Olá, visitante';
        final photoProvider = state is AuthSuccess
            ? AppImageHelper.imageProvider(state.user.photoUrl)
            : null;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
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
                              Icon(
                                Icons.location_on_rounded,
                                size: 16,
                                color: palette.brandOrange,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  locationLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.textSecondary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: palette.textSecondary,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.displayStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                      letterSpacing: -0.6,
                      height: 1.12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Tooltip(
              message: isDark ? 'Modo claro' : 'Modo escuro',
              child: Material(
                color: palette.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.control,
                  side: BorderSide(color: palette.border),
                ),
                child: InkWell(
                  onTap: () {
                    AppHaptics.selectionClick();
                    ThemeController.instance.toggleLightDark(context);
                  },
                  borderRadius: AppRadius.control,
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: AnimatedThemeIcon(
                      isDark: isDark,
                      size: 19,
                      color: isDark
                          ? AppColors.orangeLight
                          : AppColors.darkNavy,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Semantics(
              button: true,
              label: 'Abrir perfil',
              child: InkWell(
                onTap: () {
                  AppHaptics.selectionClick();
                  try {
                    context.read<NavigationCubit>().updateIndex(2);
                  } catch (_) {
                    Navigator.pushNamed(context, AppRouter.profile);
                  }
                },
                borderRadius: AppRadius.control,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: AppRadius.control,
                    border: Border.all(
                      color: palette.brandOrange,
                      width: 1.5,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: photoProvider != null
                      ? Image(
                          image: photoProvider,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.person_rounded,
                            color: palette.brandPurple,
                            size: 22,
                          ),
                        )
                      : Icon(
                          Icons.person_rounded,
                          color: palette.brandPurple,
                          size: 22,
                        ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
