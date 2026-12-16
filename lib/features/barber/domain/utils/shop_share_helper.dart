import 'package:barber_flow/core/platform/platform_capabilities.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class ShopShareHelper {
  ShopShareHelper._();

  static String buildShopLink(String shopId) =>
      'https://nareguabarber12.web.app/barbearia/$shopId';

  static String buildShareMessage(BarberProfileEntity profile) {
    final activeServices =
        profile.services.where((s) => s.isActive).take(3).toList();
    final buffer = StringBuffer()
      ..writeln('Agende seu horário na *${profile.name}* pelo NaRégua!')
      ..writeln();

    if (profile.subtitle.trim().isNotEmpty) {
      buffer.writeln(profile.subtitle.trim());
    }
    if (profile.fullAddress != 'Endereço não informado') {
      buffer.writeln('📍 ${profile.fullAddress}');
    }
    if (profile.weekdayHoursSummary != 'Fechado') {
      buffer.writeln('🕒 Seg-Sex: ${profile.weekdayHoursSummary}');
    }

    if (activeServices.isNotEmpty) {
      buffer.writeln();
      buffer.writeln('✂️ Serviços em destaque:');
      for (final svc in activeServices) {
        final price = 'R\$ ${svc.price.toStringAsFixed(2).replaceAll('.', ',')}';
        buffer.writeln('• ${svc.name} ($price)');
      }
    }

    buffer
      ..writeln()
      ..write('👉 ${buildShopLink(profile.id)}');
    return buffer.toString().trim();
  }

  static String buildBarberShopShareMessage(BarberShop shop) {
    final topServices = shop.services.take(3).toList();
    final buffer = StringBuffer()
      ..writeln('Confira a barbearia *${shop.name}* no Na Régua!')
      ..writeln();

    if (shop.subtitle.trim().isNotEmpty) {
      buffer.writeln(shop.subtitle.trim());
    }
    if (shop.address.trim().isNotEmpty &&
        shop.address.trim() != 'Endereço não informado') {
      buffer.writeln('📍 ${shop.address.trim()}');
    }
    if (shop.rating > 0) {
      buffer.writeln(
        '⭐ ${shop.rating.toStringAsFixed(1)} (${shop.reviewsCount} avaliações)',
      );
    }
    if (shop.weekdayHours.trim().isNotEmpty &&
        shop.weekdayHours.trim() != 'Fechado') {
      buffer.writeln('🕒 Seg-Sex: ${shop.weekdayHours.trim()}');
    }

    if (topServices.isNotEmpty) {
      buffer.writeln();
      buffer.writeln('✂️ Serviços em destaque:');
      for (final svc in topServices) {
        final price = 'R\$ ${svc.price.toStringAsFixed(2).replaceAll('.', ',')}';
        buffer.writeln('• ${svc.name} ($price)');
      }
    }

    buffer
      ..writeln()
      ..write('👉 ${buildShopLink(shop.id)}');
    return buffer.toString().trim();
  }

  static Uri buildWhatsAppShareUri(String message) {
    return Uri.https('wa.me', '/', {'text': message});
  }

  static Future<void> showShareSheet(
    BuildContext context, {
    required BarberProfileEntity profile,
  }) {
    return _showShareModal(
      context,
      link: buildShopLink(profile.id),
      message: buildShareMessage(profile),
      description:
          'Divulgue seu link no WhatsApp ou na bio do Instagram para receber mais agendamentos.',
    );
  }

  static Future<void> showBarberShopShareSheet(
    BuildContext context, {
    required BarberShop shop,
  }) {
    return _showShareModal(
      context,
      link: buildShopLink(shop.id),
      message: buildBarberShopShareMessage(shop),
      description:
          'Compartilhe esta barbearia com amigos pelo WhatsApp ou copie o link.',
    );
  }

  static Future<void> _showShareModal(
    BuildContext context, {
    required String link,
    required String message,
    required String description,
  }) async {
    final palette = context.palette;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Compartilhar Barbearia',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: palette.textSecondary),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  link,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(sheetContext);
                    final uri = buildWhatsAppShareUri(message);
                    final openInNewTab =
                        PlatformCapabilities.prefersNewTabForExternalLinks;
                    final launched = await launchUrl(
                      uri,
                      mode: openInNewTab
                          ? LaunchMode.platformDefault
                          : LaunchMode.externalApplication,
                      webOnlyWindowName: openInNewTab ? '_blank' : null,
                    );
                    if (!launched && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Não foi possível abrir o WhatsApp no dispositivo.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: AppIcons.whatsapp(size: 20),
                  label: const Text(
                    'Enviar no WhatsApp',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: message));
                    if (sheetContext.mounted) {
                      Navigator.pop(sheetContext);
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Mensagem e link copiados! Cole no Instagram ou WhatsApp.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text(
                    'Copiar mensagem e link',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.brandPurple,
                    side: BorderSide(color: palette.brandPurple),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
