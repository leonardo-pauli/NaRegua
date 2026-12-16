import 'package:barber_flow/core/platform/platform_capabilities.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/services/image_upload_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

typedef ImageUploadHandler = Future<String?> Function(
  ImageSource source,
  String folder,
);

class ImageUploadField extends StatefulWidget {
  final String label;
  final String? helperText;
  final String folder;
  final TextEditingController controller;
  final bool isCircular;
  final bool enableSquareCrop;
  final String? cropTitle;
  final ImageUploadHandler? onUpload;

  const ImageUploadField({
    super.key,
    required this.label,
    this.helperText,
    required this.folder,
    required this.controller,
    this.isCircular = false,
    this.enableSquareCrop = false,
    this.cropTitle,
    this.onUpload,
  });

  @override
  State<ImageUploadField> createState() => _ImageUploadFieldState();
}

class _ImageUploadFieldState extends State<ImageUploadField> {
  bool _isUploading = false;

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    if (_isUploading) return;
    setState(() => _isUploading = true);

    try {
      final url = widget.onUpload != null
          ? await widget.onUpload!(source, widget.folder)
          : widget.enableSquareCrop
          ? await ImageUploadService().pickCropAndEncode(
              context,
              source: source,
              title: widget.cropTitle ?? 'Enquadrar foto',
              showCircleGuide: widget.isCircular,
              outputSize: 360,
            )
          : await ImageUploadService().pickAndUpload(
              source: source,
              folder: widget.folder,
            );
      if (!mounted) return;
      if (url != null && url.isNotEmpty) {
        setState(() {
          widget.controller.text = url;
        });
      }
    } on ImageUploadException catch (e) {
      if (!mounted) return;
      AppToast.error(context, e.message);
    } catch (_) {
      if (!mounted) return;
      AppToast.error(context, 'Não foi possível selecionar ou enviar a imagem.');
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _showSourceSheet() async {
    if (!PlatformCapabilities.supportsCameraCapture) {
      await _pick(ImageSource.gallery);
      return;
    }

    final palette = context.palette;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Material(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(
                    Icons.photo_library_outlined,
                    color: palette.brandOrange,
                  ),
                  title: Text(
                    'Escolher da galeria',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
                ),
                ListTile(
                  leading: Icon(
                    Icons.camera_alt_outlined,
                    color: palette.brandOrange,
                  ),
                  title: Text(
                    'Tirar foto com a câmera',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (source != null) {
      await _pick(source);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final imageUrl = widget.controller.text.trim();
    final hasImage = imageUrl.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
          ),
        ),
        if ((widget.helperText ?? '').trim().isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.crop_landscape_rounded,
                size: 15,
                color: AppColors.primaryOrange,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.helperText!,
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            _buildPreview(palette, imageUrl, hasImage),
            const SizedBox(width: 14),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ResponsiveLayout.isDesktopWeb(context)
                        ? 220
                        : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 44,
                        child: OutlinedButton.icon(
                          onPressed: _isUploading ? null : _showSourceSheet,
                          icon: _isUploading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.upload_rounded, size: 18),
                          label: Text(
                            _isUploading
                                ? 'Enviando...'
                                : hasImage
                                ? 'Trocar foto'
                                : 'Enviar foto',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.brandPurple,
                            side: BorderSide(color: palette.brandPurple),
                            minimumSize: const Size(0, 44),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      if (hasImage && !_isUploading) ...[
                        const SizedBox(height: 6),
                        TextButton.icon(
                          onPressed: () {
                            setState(() => widget.controller.clear());
                          },
                          icon: Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: Colors.red.shade400,
                          ),
                          label: Text(
                            'Remover foto',
                            style: TextStyle(
                              color: Colors.red.shade400,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 32),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreview(AppPalette palette, String imageUrl, bool hasImage) {
    final child = hasImage
        ? AppNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            errorWidget: (_, _, _) => Icon(
              Icons.broken_image_outlined,
              color: palette.textMuted,
            ),
          )
        : const Icon(
            Icons.add_a_photo_outlined,
            color: AppColors.primaryOrange,
            size: 26,
          );

    if (widget.isCircular) {
      return ClipOval(
        child: Container(
          width: 72,
          height: 72,
          color: palette.surfaceElevated,
          child: child,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 96,
        height: 72,
        color: palette.surfaceElevated,
        child: child,
      ),
    );
  }
}
