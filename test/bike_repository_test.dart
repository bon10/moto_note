import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor_mentain/core/database/app_database.dart';
import 'package:motor_mentain/features/bikes/providers/bike_provider.dart';
import 'package:motor_mentain/models/bike.dart';

void main() {
  late AppDatabase db;
  late BikeRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = BikeRepository(db);
  });

  tearDown(() => db.close());

  Bike newBike({String name = 'CB400SF', String? imageFileName}) {
    final now = DateTime.now();
    return Bike(
      id: '',
      name: name,
      model: 'NC42',
      currentMileage: 1000,
      imageFileName: imageFileName,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('作成したバイクが一覧と個別取得で読める', () async {
    final created = await repository.createBike(newBike());

    expect(created.id, isNotEmpty);
    final list = await repository.watchBikes().first;
    expect(list.map((b) => b.name), ['CB400SF']);
    final single = await repository.watchBike(created.id).first;
    expect(single?.model, 'NC42');
  });

  test('更新しても作成日時は変わらず、画像を外すと null になる', () async {
    final created =
        await repository.createBike(newBike(imageFileName: 'a.jpg'));

    final edited = Bike(
      id: created.id,
      name: 'CB400SF Revo',
      model: created.model,
      currentMileage: 2000,
      imageFileName: null,
      createdAt: DateTime(2000),
      updatedAt: DateTime(2000),
    );
    await repository.updateBike(edited);

    final saved = await repository.watchBike(created.id).first;
    expect(saved?.name, 'CB400SF Revo');
    expect(saved?.currentMileage, 2000);
    expect(saved?.imageFileName, isNull);
    // DateTimeColumn は秒単位で保存されるため秒で比較する
    expect(saved!.createdAt.millisecondsSinceEpoch ~/ 1000,
        created.createdAt.millisecondsSinceEpoch ~/ 1000);
  });

  test('走行距離の更新と削除', () async {
    final created = await repository.createBike(newBike());

    await repository.updateMileage(created.id, 5234);
    expect((await repository.watchBike(created.id).first)?.currentMileage, 5234);

    await repository.deleteBike(created.id);
    expect(await repository.watchBike(created.id).first, isNull);
    expect(await repository.watchBikes().first, isEmpty);
  });
}
