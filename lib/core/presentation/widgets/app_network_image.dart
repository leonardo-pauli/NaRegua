import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Resolves both HTTP(S) URLs and compact `data:image/...;base64,...` URIs
/// stored in Firestore, caching decoded bytes in memory for smooth scrolling.
class AppImageHelper {
  AppImageHelper._();

  static const int _maxCacheEntries = 48;
  static final Map<String, Uint8List> _memoryCache = <String, Uint8List>{};

  static bool isDataUri(String? value) {
    if (value == null) return false;
    return value.trimLeft().startsWith('data:image/');
  }

  static Uint8List? decodeDataUri(String dataUri) {
    final trimmed = dataUri.trim();
    final cached = _memoryCache[trimmed];
    if (cached != null) return cached;

    final commaIndex = trimmed.indexOf(',');
    if (commaIndex < 0 || commaIndex + 1 >= trimmed.length) return null;

    try {
      final bytes = base64Decode(trimmed.substring(commaIndex + 1));
      if (_memoryCache.length >= _maxCacheEntries) {
        _memoryCache.remove(_memoryCache.keys.first);
      }
      _memoryCache[trimmed] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  static ImageProvider? imageProvider(String? url) {
    final trimmed = (url ?? '').trim();
    if (trimmed.isEmpty) return null;

    if (isDataUri(trimmed)) {
      final bytes = decodeDataUri(trimmed);
      if (bytes == null) return null;
      return MemoryImage(bytes);
    }

    return CachedNetworkImageProvider(trimmed);
  }
}

/// Drop-in replacement for [CachedNetworkImage] that supports both remote URLs
/// and compact Base64 data URIs stored in Firestore.
class AppNetworkImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget Function(BuildContext context, String url)? placeholder;
  final Widget Function(BuildContext context, String url, Object error)?
  errorWidget;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) {
      return errorWidget?.call(context, trimmed, 'empty') ??
          const SizedBox.shrink();
    }

    if (AppImageHelper.isDataUri(trimmed)) {
      final bytes = AppImageHelper.decodeDataUri(trimmed);
      if (bytes == null) {
        return errorWidget?.call(context, trimmed, 'invalid-data-uri') ??
            const SizedBox.shrink();
      }
      return Image.memory(
        bytes,
        fit: fit,
        width: width,
        height: height,
        gaplessPlayback: true,
        errorBuilder: (ctx, err, _) =>
            errorWidget?.call(ctx, trimmed, err) ?? const SizedBox.shrink(),
      );
    }

    return CachedNetworkImage(
      imageUrl: trimmed,
      fit: fit,
      width: width,
      height: height,
      placeholder: placeholder,
      errorWidget: errorWidget,
    );
  }
}
