import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/features/auth/presentation/pages/login_page.dart';
import 'package:barber_flow/features/auth/presentation/pages/register_page.dart';
import 'package:barber_flow/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:barber_flow/features/auth/presentation/pages/phone_login_page.dart';

import 'package:barber_flow/core/presentation/widgets/role_shell_page.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_clients_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_financial_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_reviews_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/edit_barber_shop_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/manage_services_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/manage_team_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/manage_time_blocks_page.dart';
import 'package:barber_flow/features/home/presentation/pages/explore_barbers_page.dart';
import 'package:barber_flow/features/home/presentation/pages/barber_deep_link_page.dart';
import 'package:barber_flow/features/home/presentation/pages/barber_detail_page.dart';
import 'package:barber_flow/features/home/presentation/pages/barbers_map_page.dart';
import 'package:barber_flow/features/onboarding/presentation/pages/barber_tour_page.dart';
import 'package:barber_flow/features/onboarding/presentation/pages/client_onboarding_page.dart';
import 'package:barber_flow/features/onboarding/presentation/pages/splash_page.dart';
import 'package:barber_flow/features/profile/presentation/pages/profile_page.dart';
import 'package:barber_flow/features/profile/presentation/pages/account_page.dart';
import 'package:barber_flow/features/profile/presentation/pages/security_page.dart';
import 'package:barber_flow/features/profile/presentation/pages/help_page.dart';
import 'package:barber_flow/features/profile/presentation/pages/about_page.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/pages/service_selection_page.dart';
import 'package:barber_flow/features/booking/presentation/pages/barber_selection_page.dart';
import 'package:barber_flow/features/booking/presentation/pages/date_time_selection_page.dart';
import 'package:barber_flow/features/booking/presentation/pages/payment_summary_page.dart';
import 'package:barber_flow/features/booking/presentation/pages/booking_details_page.dart';
import 'package:barber_flow/features/booking/presentation/pages/my_bookings_page.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // Route names
  static const String splash = '/';
  static const String clientOnboarding = '/client_onboarding';
  static const String barberTour = '/barber_tour';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot_password';
  static const String phoneLogin = '/phone_login';
  static const String home = '/home';
  static const String exploreBarbers = '/explore_barbers';
  static const String barbersMap = '/barbers_map';
  static const String barberDetail = '/barber_detail';
  static const String profile = '/profile';
  static const String bookingService = '/booking_service';
  static const String bookingBarber = '/booking_barber';
  static const String bookingDateTime = '/booking_date_time';
  static const String bookingReschedule = '/booking_reschedule';
  static const String bookingPayment = '/booking_payment';
  static const String bookingDetails = '/booking_details';
  static const String myBookings = '/my_bookings';
  static const String account = '/account';
  static const String security = '/security';
  static const String help = '/help';
  static const String about = '/about';
  static const String barberEditShop = '/barber_edit_shop';
  static const String barberManageServices = '/barber_manage_services';
  static const String barberManageTeam = '/barber_manage_team';
  static const String barberManageTimeBlocks = '/barber_manage_time_blocks';
  static const String barberFinancial = '/barber_financial';
  static const String barberClients = '/barber_clients';
  static const String barberReviews = '/barber_reviews';

  /// Extracts `<id>` from direct Web deep-link URLs like `/barbearia/<id>`.
  static String? parseBarberDeepLinkId(String? routeName) {
    if (routeName == null || routeName.trim().isEmpty) return null;
    final uri = Uri.tryParse(routeName.trim());
    if (uri == null) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length == 2 && segments[0] == 'barbearia') {
      return segments[1];
    }
    return null;
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final deepLinkShopId = parseBarberDeepLinkId(settings.name);
    if (deepLinkShopId != null) {
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => BarberDeepLinkPage(barberShopId: deepLinkShopId),
      );
    }

    switch (settings.name) {
      case splash:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SplashPage(),
        );
      case clientOnboarding:
        final isReplay = settings.arguments as bool? ?? false;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ClientOnboardingPage(isReplay: isReplay),
        );
      case barberTour:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BarberTourPage(
            userId: args?['userId'] as String? ?? '',
            shopName: args?['shopName'] as String? ?? 'Minha Barbearia',
            isReplay: args?['isReplay'] as bool? ?? true,
          ),
        );
      case login:
        final promptMessage = settings.arguments as String?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => LoginPage(promptMessage: promptMessage),
        );
      case register:
        final initialRole = settings.arguments as String? ?? 'client';
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => RegisterPage(initialRole: initialRole),
        );
      case forgotPassword:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ForgotPasswordPage(),
        );
      case phoneLogin:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PhoneLoginPage(),
        );
      case home:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const RoleShellPage(),
        );
      case exploreBarbers:
        final args = settings.arguments as ExploreBarbersArgs?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ExploreBarbersPage(
            initialQuery: args?.initialQuery ?? '',
            initialCriteria:
                args?.initialCriteria ?? const ExploreBarbersArgs().initialCriteria,
          ),
        );
      case barbersMap:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const BarbersMapPage(),
        );
      case barberDetail:
        final args = settings.arguments;
        final BarberShop? barberShop;
        final String? heroTag;
        if (args is BarberDetailArgs) {
          barberShop = args.barberShop;
          heroTag = args.heroTag;
        } else if (args is BarberShop) {
          barberShop = args;
          heroTag = null;
        } else {
          barberShop = null;
          heroTag = null;
        }
        if (barberShop == null) {
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('Barbearia')),
              body: const Center(
                child: Text('Barbearia não encontrada.'),
              ),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => BarberDetailPage(
            barberShop: barberShop!,
            heroTag: heroTag,
          ),
        );
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfilePage());
      case bookingService:
        final booking = settings.arguments as BookingEntity;
        return MaterialPageRoute(
          builder: (_) => ServiceSelectionPage(booking: booking),
        );
      case bookingBarber:
        final booking = settings.arguments as BookingEntity;
        return MaterialPageRoute(
          builder: (_) => BarberSelectionPage(booking: booking),
        );
      case bookingDateTime:
        final booking = settings.arguments as BookingEntity;
        return MaterialPageRoute(
          builder: (_) => DateTimeSelectionPage(booking: booking),
        );
      case bookingReschedule:
        final booking = settings.arguments as BookingEntity;
        return MaterialPageRoute(
          builder: (_) =>
              DateTimeSelectionPage(booking: booking, isRescheduling: true),
        );
      case bookingPayment:
        final booking = settings.arguments as BookingEntity;
        return MaterialPageRoute(
          builder: (_) => PaymentSummaryPage(booking: booking),
        );
      case bookingDetails:
        final booking = settings.arguments as BookingEntity;
        return MaterialPageRoute(
          builder: (_) => BookingDetailsPage(booking: booking),
        );
      case myBookings:
        return MaterialPageRoute(builder: (_) => const MyBookingsPage());
      case account:
        return MaterialPageRoute(builder: (_) => const AccountPage());
      case security:
        return MaterialPageRoute(builder: (_) => const SecurityPage());
      case help:
        return MaterialPageRoute(builder: (_) => const HelpPage());
      case about:
        return MaterialPageRoute(builder: (_) => const AboutPage());
      case barberEditShop:
        final profile = settings.arguments as BarberProfileEntity;
        return MaterialPageRoute(
          builder: (_) => EditBarberShopPage(profile: profile),
        );
      case barberManageServices:
        return MaterialPageRoute(builder: (_) => const ManageServicesPage());
      case barberManageTeam:
        return MaterialPageRoute(builder: (_) => const ManageTeamPage());
      case barberManageTimeBlocks:
        return MaterialPageRoute(builder: (_) => const ManageTimeBlocksPage());
      case barberFinancial:
        final agendaBloc = settings.arguments as BarberAgendaBloc;
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: agendaBloc,
            child: const BarberFinancialPage(),
          ),
        );
      case barberClients:
        final agendaBloc = settings.arguments as BarberAgendaBloc;
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: agendaBloc,
            child: const BarberClientsPage(),
          ),
        );
      case barberReviews:
        final profile = settings.arguments as BarberProfileEntity;
        return MaterialPageRoute(
          builder: (_) => BarberReviewsPage(profile: profile),
        );
      // Outras rotas serão adicionadas conforme features forem implementadas
      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Rota não encontrada'))),
        );
    }
  }
}
