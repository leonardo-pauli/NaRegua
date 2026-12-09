import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ImageUploadException implements Exception {
  final String message;

  const ImageUploadException(this.message);

  @override
  String toString() => message;
}

class ImageUploadService {
  static const int maxFileSizeBytes = 5 * 1024 * 1024; // 5 MB

  final ImagePicker _picker;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  ImageUploadService({
    ImagePicker? picker,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  }) : _picker = picker ?? ImagePicker(),
       _storage = storage ?? FirebaseStorage.instance,
       _auth = auth ?? FirebaseAuth.instance;

  static String buildStoragePath({
    required String ownerId,
    required String folder,
    int? timestampMs,
  }) {
    final ts = timestampMs ?? DateTime.now().millisecondsSinceEpoch;
    final cleanFolder = folder.replaceAll(RegExp(r'^/+|/+$'), '');
    return 'barbers/$ownerId/$cleanFolder/img_$ts.jpg';
  }

  Future<String?> pickAndUpload({
    required ImageSource source,
    required String folder,
  }) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 80,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    if (bytes.length > maxFileSizeBytes) {
      throw const ImageUploadException(
        'A imagem deve ter no máximo 5 MB.',
      );
    }

    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw const ImageUploadException(
        'Faça login para enviar imagens.',
      );
    }

    final path = buildStoragePath(ownerId: uid, folder: folder);
    try {
      final ref = _storage.ref().child(path);
      final task = await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      return await task.ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw ImageUploadException(
        e.message ?? 'Não foi possível enviar a imagem para o servidor.',
      );
    } catch (_) {
      throw const ImageUploadException(
        'Erro inesperado ao enviar a imagem. Tente novamente.',
      );
    }
  }
}
