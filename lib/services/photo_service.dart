import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/photo.dart';

class PhotoService {
  static const String _tableName = 'photos';
  static const String _bucketName = 'photos';

  final SupabaseClient? _overrideClient;

  PhotoService({SupabaseClient? client}) : _overrideClient = client;

  SupabaseClient get _client => _overrideClient ?? Supabase.instance.client;

  Stream<List<Photo>> streamPhotos() {
    return _client
        .from(_tableName)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(_fromMap).toList());
  }

  Future<List<Photo>> getPhotos({String? keyword}) async {
    final trimmed = keyword?.trim();
    final List<dynamic> rows;

    if (trimmed != null && trimmed.isNotEmpty) {
      rows = await _client
          .from(_tableName)
          .select()
          .ilike('title', '%$trimmed%')
          .order('created_at', ascending: false);
    } else {
      rows = await _client
          .from(_tableName)
          .select()
          .order('created_at', ascending: false);
    }

    return rows
        .map((row) => _fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<Photo> createPhoto({
    required String title,
    String? description,
    required XFile image,
  }) async {
    final uploaded = await _uploadImage(image);

    try {
      final row = await _client
          .from(_tableName)
          .insert({
            'title': title.trim(),
            'description': _normalizeDescription(description),
            'image_url': uploaded.url,
            'image_path': uploaded.path,
          })
          .select()
          .single();

      return _fromMap(row);
    } catch (_) {
      await _removeImageQuietly(uploaded.path);
      rethrow;
    }
  }

  Future<Photo> updatePhoto({
    required Photo photo,
    required String title,
    String? description,
    XFile? newImage,
  }) async {
    String imageUrl = photo.imageUrl;
    String imagePath = photo.imagePath;
    String? newlyUploadedPath;

    if (newImage != null) {
      final uploaded = await _uploadImage(newImage);
      imageUrl = uploaded.url;
      imagePath = uploaded.path;
      newlyUploadedPath = uploaded.path;
    }

    try {
      final row = await _client
          .from(_tableName)
          .update({
            'title': title.trim(),
            'description': _normalizeDescription(description),
            'image_url': imageUrl,
            'image_path': imagePath,
          })
          .eq('id', photo.id)
          .select()
          .single();

      if (newlyUploadedPath != null &&
          photo.imagePath.isNotEmpty &&
          photo.imagePath != newlyUploadedPath) {
        await _removeImageQuietly(photo.imagePath);
      }

      return _fromMap(row);
    } catch (_) {
      if (newlyUploadedPath != null) {
        await _removeImageQuietly(newlyUploadedPath);
      }
      rethrow;
    }
  }

  Future<void> deletePhoto(Photo photo) async {
    await _client.from(_tableName).delete().eq('id', photo.id);

    if (photo.imagePath.isNotEmpty) {
      await _client.storage.from(_bucketName).remove([photo.imagePath]);
    }
  }

  Future<({String path, String url})> _uploadImage(XFile image) async {
    final bytes = await image.readAsBytes();
    final safeName = image.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final imagePath =
        '${DateTime.now().millisecondsSinceEpoch}_${safeName.isEmpty ? 'photo.jpg' : safeName}';

    await _client.storage.from(_bucketName).uploadBinary(
          imagePath,
          bytes,
          fileOptions: FileOptions(
            contentType: _detectContentType(imagePath),
            upsert: false,
          ),
        );

    final imageUrl = _client.storage.from(_bucketName).getPublicUrl(imagePath);
    return (path: imagePath, url: imageUrl);
  }

  Future<void> _removeImageQuietly(String imagePath) async {
    if (imagePath.isEmpty) return;
    try {
      await _client.storage.from(_bucketName).remove([imagePath]);
    } catch (_) {
      // Abaikan kegagalan pembersihan berkas agar error utama tetap diteruskan.
    }
  }

  String? _normalizeDescription(String? description) {
    final trimmed = description?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }

  String _detectContentType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    return 'application/octet-stream';
  }

  Photo _fromMap(Map<String, dynamic> map) {
    final rawId = map['id'];
    final id = rawId is int ? rawId : int.parse(rawId.toString());
    final rawCreatedAt = map['created_at'];
    final createdAt = rawCreatedAt is DateTime
        ? rawCreatedAt
        : DateTime.parse(rawCreatedAt.toString());

    return Photo(
      id: id,
      title: (map['title'] ?? '') as String,
      description: map['description'] as String?,
      imageUrl: (map['image_url'] ?? '') as String,
      imagePath: (map['image_path'] ?? '') as String,
      createdAt: createdAt,
    );
  }
}
