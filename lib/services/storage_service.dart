import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instanceFor(
    bucket: 'gs://lookapp-pro-miguel26.firebasestorage.app',
  );

  Future<String> uploadPromotionImage({
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    final safeFileName = fileName.replaceAll(' ', '_');

    final ref = _storage
        .ref()
        .child('promotions/${DateTime.now().millisecondsSinceEpoch}_$safeFileName');

    // 🔥 subir archivo
    final snapshot = await ref.putData(fileBytes);

    // 🔥 obtener URL REAL (NO gs://)
    final downloadUrl = await snapshot.ref.getDownloadURL();

    print('URL FINAL: $downloadUrl');

    return downloadUrl;
  }
}
