/// Generates a standard Brazilian Pix "Copia e Cola" payload (EMV QRCPS-MPM /
/// BR Code specification with CRC16-CCITT 0x1021 checksum).
class PixPayloadGenerator {
  PixPayloadGenerator._();

  static String generate({
    required String pixKey,
    required String merchantName,
    String merchantCity = 'BRASIL',
    double? amount,
    String txId = '***',
  }) {
    final cleanKey = pixKey.trim();
    if (cleanKey.isEmpty) return '';

    final cleanName = _sanitizeAscii(merchantName, maxLength: 25, fallback: 'BARBEARIA');
    final cleanCity = _sanitizeAscii(merchantCity, maxLength: 15, fallback: 'BRASIL');
    final cleanTxId = _sanitizeTxId(txId);

    final merchantAccountInfo =
        _tlv('00', 'br.gov.bcb.pix') + _tlv('01', cleanKey);
    final additionalData = _tlv('05', cleanTxId);

    final buffer = StringBuffer()
      ..write(_tlv('00', '01')) // Payload Format Indicator
      ..write(_tlv('26', merchantAccountInfo)) // Merchant Account Info (Pix)
      ..write(_tlv('52', '0000')) // Merchant Category Code
      ..write(_tlv('53', '986')); // Transaction Currency (BRL)

    if (amount != null && amount > 0) {
      buffer.write(_tlv('54', amount.toStringAsFixed(2)));
    }

    buffer
      ..write(_tlv('58', 'BR')) // Country Code
      ..write(_tlv('59', cleanName)) // Merchant Name
      ..write(_tlv('60', cleanCity)) // Merchant City
      ..write(_tlv('62', additionalData)) // Additional Data Field (TXID)
      ..write('6304'); // CRC16 tag + length

    final payloadWithoutCrc = buffer.toString();
    final crc = computeCrc16(payloadWithoutCrc);
    return '$payloadWithoutCrc$crc';
  }

  static String _tlv(String id, String value) {
    final length = value.length.toString().padLeft(2, '0');
    return '$id$length$value';
  }

  static String _sanitizeAscii(
    String input, {
    required int maxLength,
    required String fallback,
  }) {
    const replacements = {
      'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a',
      'Á': 'A', 'À': 'A', 'Â': 'A', 'Ã': 'A', 'Ä': 'A',
      'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
      'É': 'E', 'È': 'E', 'Ê': 'E', 'Ë': 'E',
      'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
      'Í': 'I', 'Ì': 'I', 'Î': 'I', 'Ï': 'I',
      'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
      'Ó': 'O', 'Ò': 'O', 'Ô': 'O', 'Õ': 'O', 'Ö': 'O',
      'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
      'Ú': 'U', 'Ù': 'U', 'Û': 'U', 'Ü': 'U',
      'ç': 'c', 'Ç': 'C', 'ñ': 'n', 'Ñ': 'N',
    };

    final sb = StringBuffer();
    for (final char in input.trim().split('')) {
      final mapped = replacements[char] ?? char;
      if (RegExp(r'[A-Za-z0-9 \-]').hasMatch(mapped)) {
        sb.write(mapped);
      }
    }

    final normalized = sb.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.isEmpty) return fallback;
    final upper = normalized.toUpperCase();
    return upper.length > maxLength ? upper.substring(0, maxLength).trim() : upper;
  }

  static String _sanitizeTxId(String raw) {
    final trimmed = raw.trim();
    if (trimmed == '***' || trimmed.isEmpty) return '***';
    final clean = trimmed.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    if (clean.isEmpty) return '***';
    return clean.length > 25 ? clean.substring(0, 25) : clean;
  }

  /// CRC16-CCITT (polynomial 0x1021, initial value 0xFFFF) as required by BCB.
  static String computeCrc16(String payload) {
    var crc = 0xFFFF;
    final bytes = payload.codeUnits;
    for (final byte in bytes) {
      crc ^= (byte << 8);
      for (var i = 0; i < 8; i++) {
        if ((crc & 0x8000) != 0) {
          crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
        } else {
          crc = (crc << 1) & 0xFFFF;
        }
      }
    }
    return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
  }
}
