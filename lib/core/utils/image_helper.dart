import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

/// 画像処理のヘルパークラス
class ImageHelper {
  /// 画像を圧縮・リサイズ
  ///
  /// [imageFile] 圧縮する画像ファイル
  /// [maxWidth] 最大幅（デフォルト: 1920px）
  /// [quality] JPEG品質（デフォルト: 85%）
  /// 戻り値: 圧縮された画像のバイトデータ
  static Future<Uint8List> compressImage(
    File imageFile, {
    int maxWidth = 1920,
    int quality = 85,
  }) async {
    final result = await FlutterImageCompress.compressWithFile(
      imageFile.absolute.path,
      minWidth: maxWidth,
      quality: quality,
      format: CompressFormat.jpeg,
    );

    if (result == null) {
      throw Exception('画像の圧縮に失敗しました');
    }

    return result;
  }

  /// サムネイル画像を生成
  ///
  /// [imageFile] 元画像ファイル
  /// [size] サムネイルのサイズ（デフォルト: 300px）
  /// [quality] JPEG品質（デフォルト: 80%）
  /// 戻り値: サムネイル画像のバイトデータ
  static Future<Uint8List> createThumbnail(
    File imageFile, {
    int size = 300,
    int quality = 80,
  }) async {
    final result = await FlutterImageCompress.compressWithFile(
      imageFile.absolute.path,
      minWidth: size,
      minHeight: size,
      quality: quality,
      format: CompressFormat.jpeg,
    );

    if (result == null) {
      throw Exception('サムネイルの生成に失敗しました');
    }

    return result;
  }

  /// 一時ファイルを作成
  ///
  /// [bytes] ファイルのバイトデータ
  /// [fileName] ファイル名
  /// 戻り値: 作成された一時ファイル
  static Future<File> createTempFile(Uint8List bytes, String fileName) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(bytes);
    return file;
  }

  /// ファイルサイズを取得（MB単位）
  ///
  /// [file] ファイル
  /// 戻り値: ファイルサイズ（MB）
  static Future<double> getFileSizeInMB(File file) async {
    final bytes = await file.length();
    return bytes / (1024 * 1024);
  }

  /// 画像ファイルかどうかを判定
  ///
  /// [file] ファイル
  /// 戻り値: 画像ファイルの場合true
  static bool isImageFile(File file) {
    final extension = file.path.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension);
  }
}
