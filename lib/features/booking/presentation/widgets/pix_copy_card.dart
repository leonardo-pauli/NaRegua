import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/core/utils/pix_payload_generator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PixCopyCard extends StatefulWidget {
  final String pixKey;
  final String merchantName;
  final String merchantCity;
  final double amount;
  final String? txId;
  final String? barbershopPhone;
  final String? whatsappMessage;

  const PixCopyCard({
    super.key,
    required this.pixKey,
    required this.merchantName,
    this.merchantCity = 'BRASIL',
    required this.amount,
    this.txId,
    this.barbershopPhone,
    this.whatsappMessage,
  });

  @override
  State<PixCopyCard> createState() => _PixCopyCardState();
}

class _PixCopyCardState extends State<PixCopyCard> {
  bool _copied = false;

  String get _payload => PixPayloadGenerator.generate(
    pixKey: widget.pixKey,
    merchantName: widget.merchantName,
    merchantCity: widget.merchantCity,
    amount: widget.amount,
    txId: widget.txId ?? '***',
  );

  Future<void> _copyCode() async {
    final code = _payload;
    if (code.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Código Pix Copia e Cola copiado!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDarkMode;
    final payload = _payload;
    if (payload.isEmpty) return const SizedBox.shrink();

    final hasWhatsApp = (widget.barbershopPhone ?? '').trim().isNotEmpty;
    final tealAccent = isDark ? Colors.tealAccent.shade200 : Colors.teal.shade800;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.teal.withValues(alpha: 0.14)
            : Colors.teal.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.teal.withValues(alpha: 0.35)
              : Colors.teal.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.pix_rounded, size: 20, color: tealAccent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pix Copia e Cola • R\$ ${widget.amount.toStringAsFixed(2).replaceAll('.', ',')}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.tealAccent.shade100 : Colors.teal.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Chave: ${widget.pixKey}',
            style: TextStyle(fontSize: 12, color: tealAccent),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: palette.border),
            ),
            child: Text(
              payload,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'monospace',
                color: palette.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _copyCode,
              icon: Icon(
                _copied ? Icons.check_rounded : Icons.copy_rounded,
                size: 18,
              ),
              label: Text(
                _copied ? 'Código Pix copiado!' : 'Copiar código Pix',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          if (hasWhatsApp) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                ExternalLauncher.openWhatsApp(
                  context,
                  phoneNumber: widget.barbershopPhone!,
                  message:
                      widget.whatsappMessage ??
                      'Olá! Segue o comprovante do Pix referente ao meu agendamento.',
                );
              },
              icon: const Icon(
                Icons.chat_rounded,
                size: 16,
                color: Color(0xFF25D366),
              ),
              label: Text(
                'Enviar comprovante no WhatsApp',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? const Color(0xFF4ADE80) : Colors.green.shade800,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
