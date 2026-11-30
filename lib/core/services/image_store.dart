import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../utils/image_helper.dart';

/// 端末内のアプリ用ディレクトリに画像を保存・削除する
///
/// DB には画像のファイル名だけを保存し、実ファイルのパスはここで組み立てる。
/// iOS ではアプリ更新時にアプリのデータ領域のパスが変わるため、
/// フルパスを DB に保存すると更新後に画像が見つからなくなる。
class ImageStore {
  static final ImageStore instance = ImageStore._();
  ImageStore._();

  static const _bikeImageDirName = 'bike_images';
  final _uuid = const Uuid();
  late final Directory _bikeImageDir;

  /// 起動時に一度だけ呼ぶ。画像を同期的に表示できるよう保存先を確定しておく
  Future<void> initialize() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    _bikeImageDir = Directory('${documentsDir.path}/$_bikeImageDirName');
    if (!await _bikeImageDir.exists()) {
      await _bikeImageDir.create(recursive: true);
    }
  }

  /// バイク画像のファイル名から実ファイルを返す
  File bikeImageFile(String fileName) => File('${_bikeImageDir.path}/$fileName');

  /// 画像を圧縮して保存し、保存したファイル名を返す
  Future<String> saveBikeImage(File source) async {
    final bytes = await ImageHelper.compressImage(source);
    final fileName = '${_uuid.v4()}.jpg';
    await bikeImageFile(fileName).writeAsBytes(bytes);
    return fileName;
  }

  /// バイク画像を削除する。ファイルが既に無い場合は何もしない
  Future<void> deleteBikeImage(String fileName) async {
    final file = bikeImageFile(fileName);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
