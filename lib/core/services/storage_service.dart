import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../utils/image_helper.dart';

/// Supabase Storageを使った画像管理サービス
class StorageService {
  static final StorageService instance = StorageService._();
  StorageService._();

  final SupabaseClient _client = Supabase.instance.client;
  final _uuid = const Uuid();

  /// バイク画像をアップロード
  ///
  /// [userId] ユーザーID
  /// [bikeId] バイクID
  /// [imageFile] アップロードする画像ファイル
  /// 戻り値: アップロードされた画像のURL
  Future<String> uploadBikeImage({
    required String userId,
    required String bikeId,
    required File imageFile,
  }) async {
    // 画像を圧縮・リサイズ
    final compressedImage = await ImageHelper.compressImage(imageFile);

    // ファイル名を生成
    final fileName = '${_uuid.v4()}.jpg';
    final filePath = '$userId/bikes/$bikeId/$fileName';

    // Storageにアップロード
    await _client.storage.from('bikes').uploadBinary(
          filePath,
          compressedImage,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        );

    // 公開URLを取得
    final url = _client.storage.from('bikes').getPublicUrl(filePath);
    return url;
  }

  /// メンテナンス記録の画像をアップロード
  ///
  /// [userId] ユーザーID
  /// [recordId] メンテナンス記録ID
  /// [imageFile] アップロードする画像ファイル
  /// 戻り値: {imageUrl, thumbnailUrl}
  Future<Map<String, String>> uploadMaintenanceImage({
    required String userId,
    required String recordId,
    required File imageFile,
  }) async {
    // 画像を圧縮・リサイズ
    final compressedImage = await ImageHelper.compressImage(imageFile);
    final thumbnail = await ImageHelper.createThumbnail(imageFile);

    // ファイル名を生成
    final imageId = _uuid.v4();
    final imagePath = '$userId/maintenance/$recordId/$imageId.jpg';
    final thumbnailPath = '$userId/maintenance/$recordId/${imageId}_thumb.jpg';

    // フルサイズ画像をアップロード
    await _client.storage.from('maintenance').uploadBinary(
          imagePath,
          compressedImage,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        );

    // サムネイルをアップロード
    await _client.storage.from('maintenance').uploadBinary(
          thumbnailPath,
          thumbnail,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        );

    // 公開URLを取得
    final imageUrl = _client.storage.from('maintenance').getPublicUrl(imagePath);
    final thumbnailUrl = _client.storage.from('maintenance').getPublicUrl(thumbnailPath);

    return {
      'imageUrl': imageUrl,
      'thumbnailUrl': thumbnailUrl,
    };
  }

  /// バイク画像を削除
  ///
  /// [imageUrl] 削除する画像のURL
  Future<void> deleteBikeImage(String imageUrl) async {
    try {
      // URLからパスを抽出
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;

      // "storage/v1/object/public/bikes/" の後のパスを取得
      final bucketIndex = pathSegments.indexOf('bikes');
      if (bucketIndex == -1) return;

      final filePath = pathSegments.sublist(bucketIndex + 1).join('/');

      // Storageから削除
      await _client.storage.from('bikes').remove([filePath]);
    } catch (e) {
      // エラーが発生しても続行（画像が既に削除されている可能性がある）
      print('Error deleting bike image: $e');
    }
  }

  /// メンテナンス画像を削除
  ///
  /// [imageUrl] 削除する画像のURL
  /// [thumbnailUrl] 削除するサムネイルのURL
  Future<void> deleteMaintenanceImage({
    required String imageUrl,
    String? thumbnailUrl,
  }) async {
    try {
      final filesToDelete = <String>[];

      // メイン画像のパスを抽出
      final imageUri = Uri.parse(imageUrl);
      final imagePathSegments = imageUri.pathSegments;
      final imageBucketIndex = imagePathSegments.indexOf('maintenance');
      if (imageBucketIndex != -1) {
        final imagePath = imagePathSegments.sublist(imageBucketIndex + 1).join('/');
        filesToDelete.add(imagePath);
      }

      // サムネイルのパスを抽出
      if (thumbnailUrl != null) {
        final thumbUri = Uri.parse(thumbnailUrl);
        final thumbPathSegments = thumbUri.pathSegments;
        final thumbBucketIndex = thumbPathSegments.indexOf('maintenance');
        if (thumbBucketIndex != -1) {
          final thumbPath = thumbPathSegments.sublist(thumbBucketIndex + 1).join('/');
          filesToDelete.add(thumbPath);
        }
      }

      // Storageから削除
      if (filesToDelete.isNotEmpty) {
        await _client.storage.from('maintenance').remove(filesToDelete);
      }
    } catch (e) {
      // エラーが発生しても続行
      print('Error deleting maintenance image: $e');
    }
  }

  /// 複数のメンテナンス画像を削除
  Future<void> deleteMaintenanceImages(List<Map<String, String>> images) async {
    for (final image in images) {
      await deleteMaintenanceImage(
        imageUrl: image['imageUrl']!,
        thumbnailUrl: image['thumbnailUrl'],
      );
    }
  }
}
