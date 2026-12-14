// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BikesTable extends Bikes with TableInfo<$BikesTable, BikeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BikesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _manufacturerMeta =
      const VerificationMeta('manufacturer');
  @override
  late final GeneratedColumn<String> manufacturer = GeneratedColumn<String>(
      'manufacturer', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
      'model', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
      'year', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _displacementMeta =
      const VerificationMeta('displacement');
  @override
  late final GeneratedColumn<int> displacement = GeneratedColumn<int>(
      'displacement', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _purchaseDateMeta =
      const VerificationMeta('purchaseDate');
  @override
  late final GeneratedColumn<DateTime> purchaseDate = GeneratedColumn<DateTime>(
      'purchase_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _purchasePriceMeta =
      const VerificationMeta('purchasePrice');
  @override
  late final GeneratedColumn<int> purchasePrice = GeneratedColumn<int>(
      'purchase_price', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _licensePlateMeta =
      const VerificationMeta('licensePlate');
  @override
  late final GeneratedColumn<String> licensePlate = GeneratedColumn<String>(
      'license_plate', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _vinMeta = const VerificationMeta('vin');
  @override
  late final GeneratedColumn<String> vin = GeneratedColumn<String>(
      'vin', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
      'color', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _currentMileageMeta =
      const VerificationMeta('currentMileage');
  @override
  late final GeneratedColumn<double> currentMileage = GeneratedColumn<double>(
      'current_mileage', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _imageFileNameMeta =
      const VerificationMeta('imageFileName');
  @override
  late final GeneratedColumn<String> imageFileName = GeneratedColumn<String>(
      'image_file_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        manufacturer,
        model,
        year,
        displacement,
        purchaseDate,
        purchasePrice,
        licensePlate,
        vin,
        color,
        currentMileage,
        imageFileName,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bikes';
  @override
  VerificationContext validateIntegrity(Insertable<BikeRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('manufacturer')) {
      context.handle(
          _manufacturerMeta,
          manufacturer.isAcceptableOrUnknown(
              data['manufacturer']!, _manufacturerMeta));
    }
    if (data.containsKey('model')) {
      context.handle(
          _modelMeta, model.isAcceptableOrUnknown(data['model']!, _modelMeta));
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
          _yearMeta, year.isAcceptableOrUnknown(data['year']!, _yearMeta));
    }
    if (data.containsKey('displacement')) {
      context.handle(
          _displacementMeta,
          displacement.isAcceptableOrUnknown(
              data['displacement']!, _displacementMeta));
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
          _purchaseDateMeta,
          purchaseDate.isAcceptableOrUnknown(
              data['purchase_date']!, _purchaseDateMeta));
    }
    if (data.containsKey('purchase_price')) {
      context.handle(
          _purchasePriceMeta,
          purchasePrice.isAcceptableOrUnknown(
              data['purchase_price']!, _purchasePriceMeta));
    }
    if (data.containsKey('license_plate')) {
      context.handle(
          _licensePlateMeta,
          licensePlate.isAcceptableOrUnknown(
              data['license_plate']!, _licensePlateMeta));
    }
    if (data.containsKey('vin')) {
      context.handle(
          _vinMeta, vin.isAcceptableOrUnknown(data['vin']!, _vinMeta));
    }
    if (data.containsKey('color')) {
      context.handle(
          _colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('current_mileage')) {
      context.handle(
          _currentMileageMeta,
          currentMileage.isAcceptableOrUnknown(
              data['current_mileage']!, _currentMileageMeta));
    }
    if (data.containsKey('image_file_name')) {
      context.handle(
          _imageFileNameMeta,
          imageFileName.isAcceptableOrUnknown(
              data['image_file_name']!, _imageFileNameMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BikeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BikeRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      manufacturer: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}manufacturer']),
      model: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}model'])!,
      year: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}year']),
      displacement: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}displacement']),
      purchaseDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}purchase_date']),
      purchasePrice: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}purchase_price']),
      licensePlate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}license_plate']),
      vin: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vin']),
      color: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color']),
      currentMileage: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}current_mileage'])!,
      imageFileName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_file_name']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $BikesTable createAlias(String alias) {
    return $BikesTable(attachedDatabase, alias);
  }
}

class BikeRow extends DataClass implements Insertable<BikeRow> {
  final String id;
  final String name;
  final String? manufacturer;
  final String model;
  final int? year;
  final int? displacement;
  final DateTime? purchaseDate;
  final int? purchasePrice;
  final String? licensePlate;
  final String? vin;
  final String? color;

  /// 現在の走行距離（km）。オドメーターが 100 m の位まで表示する車両があるため、小数で持つ
  final double currentMileage;

  /// 画像のファイル名。フルパスを保存しないのは、iOS ではアプリ更新時に
  /// アプリのデータ領域のパスが変わるため（実体は ImageStore が解決する）
  final String? imageFileName;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BikeRow(
      {required this.id,
      required this.name,
      this.manufacturer,
      required this.model,
      this.year,
      this.displacement,
      this.purchaseDate,
      this.purchasePrice,
      this.licensePlate,
      this.vin,
      this.color,
      required this.currentMileage,
      this.imageFileName,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || manufacturer != null) {
      map['manufacturer'] = Variable<String>(manufacturer);
    }
    map['model'] = Variable<String>(model);
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || displacement != null) {
      map['displacement'] = Variable<int>(displacement);
    }
    if (!nullToAbsent || purchaseDate != null) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate);
    }
    if (!nullToAbsent || purchasePrice != null) {
      map['purchase_price'] = Variable<int>(purchasePrice);
    }
    if (!nullToAbsent || licensePlate != null) {
      map['license_plate'] = Variable<String>(licensePlate);
    }
    if (!nullToAbsent || vin != null) {
      map['vin'] = Variable<String>(vin);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['current_mileage'] = Variable<double>(currentMileage);
    if (!nullToAbsent || imageFileName != null) {
      map['image_file_name'] = Variable<String>(imageFileName);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BikesCompanion toCompanion(bool nullToAbsent) {
    return BikesCompanion(
      id: Value(id),
      name: Value(name),
      manufacturer: manufacturer == null && nullToAbsent
          ? const Value.absent()
          : Value(manufacturer),
      model: Value(model),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      displacement: displacement == null && nullToAbsent
          ? const Value.absent()
          : Value(displacement),
      purchaseDate: purchaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseDate),
      purchasePrice: purchasePrice == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasePrice),
      licensePlate: licensePlate == null && nullToAbsent
          ? const Value.absent()
          : Value(licensePlate),
      vin: vin == null && nullToAbsent ? const Value.absent() : Value(vin),
      color:
          color == null && nullToAbsent ? const Value.absent() : Value(color),
      currentMileage: Value(currentMileage),
      imageFileName: imageFileName == null && nullToAbsent
          ? const Value.absent()
          : Value(imageFileName),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BikeRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BikeRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      manufacturer: serializer.fromJson<String?>(json['manufacturer']),
      model: serializer.fromJson<String>(json['model']),
      year: serializer.fromJson<int?>(json['year']),
      displacement: serializer.fromJson<int?>(json['displacement']),
      purchaseDate: serializer.fromJson<DateTime?>(json['purchaseDate']),
      purchasePrice: serializer.fromJson<int?>(json['purchasePrice']),
      licensePlate: serializer.fromJson<String?>(json['licensePlate']),
      vin: serializer.fromJson<String?>(json['vin']),
      color: serializer.fromJson<String?>(json['color']),
      currentMileage: serializer.fromJson<double>(json['currentMileage']),
      imageFileName: serializer.fromJson<String?>(json['imageFileName']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'manufacturer': serializer.toJson<String?>(manufacturer),
      'model': serializer.toJson<String>(model),
      'year': serializer.toJson<int?>(year),
      'displacement': serializer.toJson<int?>(displacement),
      'purchaseDate': serializer.toJson<DateTime?>(purchaseDate),
      'purchasePrice': serializer.toJson<int?>(purchasePrice),
      'licensePlate': serializer.toJson<String?>(licensePlate),
      'vin': serializer.toJson<String?>(vin),
      'color': serializer.toJson<String?>(color),
      'currentMileage': serializer.toJson<double>(currentMileage),
      'imageFileName': serializer.toJson<String?>(imageFileName),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BikeRow copyWith(
          {String? id,
          String? name,
          Value<String?> manufacturer = const Value.absent(),
          String? model,
          Value<int?> year = const Value.absent(),
          Value<int?> displacement = const Value.absent(),
          Value<DateTime?> purchaseDate = const Value.absent(),
          Value<int?> purchasePrice = const Value.absent(),
          Value<String?> licensePlate = const Value.absent(),
          Value<String?> vin = const Value.absent(),
          Value<String?> color = const Value.absent(),
          double? currentMileage,
          Value<String?> imageFileName = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      BikeRow(
        id: id ?? this.id,
        name: name ?? this.name,
        manufacturer:
            manufacturer.present ? manufacturer.value : this.manufacturer,
        model: model ?? this.model,
        year: year.present ? year.value : this.year,
        displacement:
            displacement.present ? displacement.value : this.displacement,
        purchaseDate:
            purchaseDate.present ? purchaseDate.value : this.purchaseDate,
        purchasePrice:
            purchasePrice.present ? purchasePrice.value : this.purchasePrice,
        licensePlate:
            licensePlate.present ? licensePlate.value : this.licensePlate,
        vin: vin.present ? vin.value : this.vin,
        color: color.present ? color.value : this.color,
        currentMileage: currentMileage ?? this.currentMileage,
        imageFileName:
            imageFileName.present ? imageFileName.value : this.imageFileName,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  BikeRow copyWithCompanion(BikesCompanion data) {
    return BikeRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      manufacturer: data.manufacturer.present
          ? data.manufacturer.value
          : this.manufacturer,
      model: data.model.present ? data.model.value : this.model,
      year: data.year.present ? data.year.value : this.year,
      displacement: data.displacement.present
          ? data.displacement.value
          : this.displacement,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      purchasePrice: data.purchasePrice.present
          ? data.purchasePrice.value
          : this.purchasePrice,
      licensePlate: data.licensePlate.present
          ? data.licensePlate.value
          : this.licensePlate,
      vin: data.vin.present ? data.vin.value : this.vin,
      color: data.color.present ? data.color.value : this.color,
      currentMileage: data.currentMileage.present
          ? data.currentMileage.value
          : this.currentMileage,
      imageFileName: data.imageFileName.present
          ? data.imageFileName.value
          : this.imageFileName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BikeRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('displacement: $displacement, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('licensePlate: $licensePlate, ')
          ..write('vin: $vin, ')
          ..write('color: $color, ')
          ..write('currentMileage: $currentMileage, ')
          ..write('imageFileName: $imageFileName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      manufacturer,
      model,
      year,
      displacement,
      purchaseDate,
      purchasePrice,
      licensePlate,
      vin,
      color,
      currentMileage,
      imageFileName,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BikeRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.manufacturer == this.manufacturer &&
          other.model == this.model &&
          other.year == this.year &&
          other.displacement == this.displacement &&
          other.purchaseDate == this.purchaseDate &&
          other.purchasePrice == this.purchasePrice &&
          other.licensePlate == this.licensePlate &&
          other.vin == this.vin &&
          other.color == this.color &&
          other.currentMileage == this.currentMileage &&
          other.imageFileName == this.imageFileName &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BikesCompanion extends UpdateCompanion<BikeRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> manufacturer;
  final Value<String> model;
  final Value<int?> year;
  final Value<int?> displacement;
  final Value<DateTime?> purchaseDate;
  final Value<int?> purchasePrice;
  final Value<String?> licensePlate;
  final Value<String?> vin;
  final Value<String?> color;
  final Value<double> currentMileage;
  final Value<String?> imageFileName;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const BikesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.manufacturer = const Value.absent(),
    this.model = const Value.absent(),
    this.year = const Value.absent(),
    this.displacement = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    this.licensePlate = const Value.absent(),
    this.vin = const Value.absent(),
    this.color = const Value.absent(),
    this.currentMileage = const Value.absent(),
    this.imageFileName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BikesCompanion.insert({
    required String id,
    required String name,
    this.manufacturer = const Value.absent(),
    required String model,
    this.year = const Value.absent(),
    this.displacement = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    this.licensePlate = const Value.absent(),
    this.vin = const Value.absent(),
    this.color = const Value.absent(),
    this.currentMileage = const Value.absent(),
    this.imageFileName = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        model = Value(model),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<BikeRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? manufacturer,
    Expression<String>? model,
    Expression<int>? year,
    Expression<int>? displacement,
    Expression<DateTime>? purchaseDate,
    Expression<int>? purchasePrice,
    Expression<String>? licensePlate,
    Expression<String>? vin,
    Expression<String>? color,
    Expression<double>? currentMileage,
    Expression<String>? imageFileName,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (manufacturer != null) 'manufacturer': manufacturer,
      if (model != null) 'model': model,
      if (year != null) 'year': year,
      if (displacement != null) 'displacement': displacement,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (purchasePrice != null) 'purchase_price': purchasePrice,
      if (licensePlate != null) 'license_plate': licensePlate,
      if (vin != null) 'vin': vin,
      if (color != null) 'color': color,
      if (currentMileage != null) 'current_mileage': currentMileage,
      if (imageFileName != null) 'image_file_name': imageFileName,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BikesCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? manufacturer,
      Value<String>? model,
      Value<int?>? year,
      Value<int?>? displacement,
      Value<DateTime?>? purchaseDate,
      Value<int?>? purchasePrice,
      Value<String?>? licensePlate,
      Value<String?>? vin,
      Value<String?>? color,
      Value<double>? currentMileage,
      Value<String?>? imageFileName,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return BikesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      year: year ?? this.year,
      displacement: displacement ?? this.displacement,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      licensePlate: licensePlate ?? this.licensePlate,
      vin: vin ?? this.vin,
      color: color ?? this.color,
      currentMileage: currentMileage ?? this.currentMileage,
      imageFileName: imageFileName ?? this.imageFileName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (manufacturer.present) {
      map['manufacturer'] = Variable<String>(manufacturer.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (displacement.present) {
      map['displacement'] = Variable<int>(displacement.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate.value);
    }
    if (purchasePrice.present) {
      map['purchase_price'] = Variable<int>(purchasePrice.value);
    }
    if (licensePlate.present) {
      map['license_plate'] = Variable<String>(licensePlate.value);
    }
    if (vin.present) {
      map['vin'] = Variable<String>(vin.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (currentMileage.present) {
      map['current_mileage'] = Variable<double>(currentMileage.value);
    }
    if (imageFileName.present) {
      map['image_file_name'] = Variable<String>(imageFileName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BikesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('displacement: $displacement, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('licensePlate: $licensePlate, ')
          ..write('vin: $vin, ')
          ..write('color: $color, ')
          ..write('currentMileage: $currentMileage, ')
          ..write('imageFileName: $imageFileName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceCategoriesTable extends MaintenanceCategories
    with TableInfo<$MaintenanceCategoriesTable, MaintenanceCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _intervalKmMeta =
      const VerificationMeta('intervalKm');
  @override
  late final GeneratedColumn<int> intervalKm = GeneratedColumn<int>(
      'interval_km', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _intervalMonthsMeta =
      const VerificationMeta('intervalMonths');
  @override
  late final GeneratedColumn<int> intervalMonths = GeneratedColumn<int>(
      'interval_months', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _isCustomPartMeta =
      const VerificationMeta('isCustomPart');
  @override
  late final GeneratedColumn<bool> isCustomPart = GeneratedColumn<bool>(
      'is_custom_part', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_custom_part" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, intervalKm, intervalMonths, isCustomPart, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_categories';
  @override
  VerificationContext validateIntegrity(
      Insertable<MaintenanceCategoryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('interval_km')) {
      context.handle(
          _intervalKmMeta,
          intervalKm.isAcceptableOrUnknown(
              data['interval_km']!, _intervalKmMeta));
    }
    if (data.containsKey('interval_months')) {
      context.handle(
          _intervalMonthsMeta,
          intervalMonths.isAcceptableOrUnknown(
              data['interval_months']!, _intervalMonthsMeta));
    }
    if (data.containsKey('is_custom_part')) {
      context.handle(
          _isCustomPartMeta,
          isCustomPart.isAcceptableOrUnknown(
              data['is_custom_part']!, _isCustomPartMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaintenanceCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceCategoryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      intervalKm: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}interval_km']),
      intervalMonths: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}interval_months']),
      isCustomPart: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_custom_part'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $MaintenanceCategoriesTable createAlias(String alias) {
    return $MaintenanceCategoriesTable(attachedDatabase, alias);
  }
}

class MaintenanceCategoryRow extends DataClass
    implements Insertable<MaintenanceCategoryRow> {
  final String id;
  final String name;
  final int? intervalKm;
  final int? intervalMonths;
  final bool isCustomPart;
  final int sortOrder;
  const MaintenanceCategoryRow(
      {required this.id,
      required this.name,
      this.intervalKm,
      this.intervalMonths,
      required this.isCustomPart,
      required this.sortOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || intervalKm != null) {
      map['interval_km'] = Variable<int>(intervalKm);
    }
    if (!nullToAbsent || intervalMonths != null) {
      map['interval_months'] = Variable<int>(intervalMonths);
    }
    map['is_custom_part'] = Variable<bool>(isCustomPart);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  MaintenanceCategoriesCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      intervalKm: intervalKm == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalKm),
      intervalMonths: intervalMonths == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalMonths),
      isCustomPart: Value(isCustomPart),
      sortOrder: Value(sortOrder),
    );
  }

  factory MaintenanceCategoryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceCategoryRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      intervalKm: serializer.fromJson<int?>(json['intervalKm']),
      intervalMonths: serializer.fromJson<int?>(json['intervalMonths']),
      isCustomPart: serializer.fromJson<bool>(json['isCustomPart']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'intervalKm': serializer.toJson<int?>(intervalKm),
      'intervalMonths': serializer.toJson<int?>(intervalMonths),
      'isCustomPart': serializer.toJson<bool>(isCustomPart),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  MaintenanceCategoryRow copyWith(
          {String? id,
          String? name,
          Value<int?> intervalKm = const Value.absent(),
          Value<int?> intervalMonths = const Value.absent(),
          bool? isCustomPart,
          int? sortOrder}) =>
      MaintenanceCategoryRow(
        id: id ?? this.id,
        name: name ?? this.name,
        intervalKm: intervalKm.present ? intervalKm.value : this.intervalKm,
        intervalMonths:
            intervalMonths.present ? intervalMonths.value : this.intervalMonths,
        isCustomPart: isCustomPart ?? this.isCustomPart,
        sortOrder: sortOrder ?? this.sortOrder,
      );
  MaintenanceCategoryRow copyWithCompanion(
      MaintenanceCategoriesCompanion data) {
    return MaintenanceCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      intervalKm:
          data.intervalKm.present ? data.intervalKm.value : this.intervalKm,
      intervalMonths: data.intervalMonths.present
          ? data.intervalMonths.value
          : this.intervalMonths,
      isCustomPart: data.isCustomPart.present
          ? data.isCustomPart.value
          : this.isCustomPart,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceCategoryRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('intervalKm: $intervalKm, ')
          ..write('intervalMonths: $intervalMonths, ')
          ..write('isCustomPart: $isCustomPart, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, name, intervalKm, intervalMonths, isCustomPart, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceCategoryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.intervalKm == this.intervalKm &&
          other.intervalMonths == this.intervalMonths &&
          other.isCustomPart == this.isCustomPart &&
          other.sortOrder == this.sortOrder);
}

class MaintenanceCategoriesCompanion
    extends UpdateCompanion<MaintenanceCategoryRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int?> intervalKm;
  final Value<int?> intervalMonths;
  final Value<bool> isCustomPart;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const MaintenanceCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.intervalKm = const Value.absent(),
    this.intervalMonths = const Value.absent(),
    this.isCustomPart = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceCategoriesCompanion.insert({
    required String id,
    required String name,
    this.intervalKm = const Value.absent(),
    this.intervalMonths = const Value.absent(),
    this.isCustomPart = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name);
  static Insertable<MaintenanceCategoryRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? intervalKm,
    Expression<int>? intervalMonths,
    Expression<bool>? isCustomPart,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (intervalKm != null) 'interval_km': intervalKm,
      if (intervalMonths != null) 'interval_months': intervalMonths,
      if (isCustomPart != null) 'is_custom_part': isCustomPart,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceCategoriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<int?>? intervalKm,
      Value<int?>? intervalMonths,
      Value<bool>? isCustomPart,
      Value<int>? sortOrder,
      Value<int>? rowid}) {
    return MaintenanceCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      intervalKm: intervalKm ?? this.intervalKm,
      intervalMonths: intervalMonths ?? this.intervalMonths,
      isCustomPart: isCustomPart ?? this.isCustomPart,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (intervalKm.present) {
      map['interval_km'] = Variable<int>(intervalKm.value);
    }
    if (intervalMonths.present) {
      map['interval_months'] = Variable<int>(intervalMonths.value);
    }
    if (isCustomPart.present) {
      map['is_custom_part'] = Variable<bool>(isCustomPart.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('intervalKm: $intervalKm, ')
          ..write('intervalMonths: $intervalMonths, ')
          ..write('isCustomPart: $isCustomPart, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceRecordsTable extends MaintenanceRecords
    with TableInfo<$MaintenanceRecordsTable, MaintenanceRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bikeIdMeta = const VerificationMeta('bikeId');
  @override
  late final GeneratedColumn<String> bikeId = GeneratedColumn<String>(
      'bike_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES bikes (id) ON DELETE CASCADE'));
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES maintenance_categories (id)'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _mileageMeta =
      const VerificationMeta('mileage');
  @override
  late final GeneratedColumn<double> mileage = GeneratedColumn<double>(
      'mileage', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  late final GeneratedColumnWithTypeConverter<WorkType, String> workType =
      GeneratedColumn<String>('work_type', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<WorkType>($MaintenanceRecordsTable.$converterworkType);
  static const VerificationMeta _shopNameMeta =
      const VerificationMeta('shopName');
  @override
  late final GeneratedColumn<String> shopName = GeneratedColumn<String>(
      'shop_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
      'cost', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _partNameMeta =
      const VerificationMeta('partName');
  @override
  late final GeneratedColumn<String> partName = GeneratedColumn<String>(
      'part_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        bikeId,
        categoryId,
        date,
        mileage,
        workType,
        shopName,
        cost,
        partName,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_records';
  @override
  VerificationContext validateIntegrity(
      Insertable<MaintenanceRecordRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bike_id')) {
      context.handle(_bikeIdMeta,
          bikeId.isAcceptableOrUnknown(data['bike_id']!, _bikeIdMeta));
    } else if (isInserting) {
      context.missing(_bikeIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('mileage')) {
      context.handle(_mileageMeta,
          mileage.isAcceptableOrUnknown(data['mileage']!, _mileageMeta));
    }
    if (data.containsKey('shop_name')) {
      context.handle(_shopNameMeta,
          shopName.isAcceptableOrUnknown(data['shop_name']!, _shopNameMeta));
    }
    if (data.containsKey('cost')) {
      context.handle(
          _costMeta, cost.isAcceptableOrUnknown(data['cost']!, _costMeta));
    }
    if (data.containsKey('part_name')) {
      context.handle(_partNameMeta,
          partName.isAcceptableOrUnknown(data['part_name']!, _partNameMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaintenanceRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceRecordRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      bikeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bike_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      mileage: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}mileage']),
      workType: $MaintenanceRecordsTable.$converterworkType.fromSql(
          attachedDatabase.typeMapping
              .read(DriftSqlType.string, data['${effectivePrefix}work_type'])!),
      shopName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_name']),
      cost: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cost']),
      partName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}part_name']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $MaintenanceRecordsTable createAlias(String alias) {
    return $MaintenanceRecordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<WorkType, String, String> $converterworkType =
      const EnumNameConverter<WorkType>(WorkType.values);
}

class MaintenanceRecordRow extends DataClass
    implements Insertable<MaintenanceRecordRow> {
  final String id;
  final String bikeId;
  final String categoryId;
  final DateTime date;
  final double? mileage;
  final WorkType workType;
  final String? shopName;
  final int? cost;
  final String? partName;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MaintenanceRecordRow(
      {required this.id,
      required this.bikeId,
      required this.categoryId,
      required this.date,
      this.mileage,
      required this.workType,
      this.shopName,
      this.cost,
      this.partName,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bike_id'] = Variable<String>(bikeId);
    map['category_id'] = Variable<String>(categoryId);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || mileage != null) {
      map['mileage'] = Variable<double>(mileage);
    }
    {
      map['work_type'] = Variable<String>(
          $MaintenanceRecordsTable.$converterworkType.toSql(workType));
    }
    if (!nullToAbsent || shopName != null) {
      map['shop_name'] = Variable<String>(shopName);
    }
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    if (!nullToAbsent || partName != null) {
      map['part_name'] = Variable<String>(partName);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MaintenanceRecordsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceRecordsCompanion(
      id: Value(id),
      bikeId: Value(bikeId),
      categoryId: Value(categoryId),
      date: Value(date),
      mileage: mileage == null && nullToAbsent
          ? const Value.absent()
          : Value(mileage),
      workType: Value(workType),
      shopName: shopName == null && nullToAbsent
          ? const Value.absent()
          : Value(shopName),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      partName: partName == null && nullToAbsent
          ? const Value.absent()
          : Value(partName),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MaintenanceRecordRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceRecordRow(
      id: serializer.fromJson<String>(json['id']),
      bikeId: serializer.fromJson<String>(json['bikeId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      date: serializer.fromJson<DateTime>(json['date']),
      mileage: serializer.fromJson<double?>(json['mileage']),
      workType: $MaintenanceRecordsTable.$converterworkType
          .fromJson(serializer.fromJson<String>(json['workType'])),
      shopName: serializer.fromJson<String?>(json['shopName']),
      cost: serializer.fromJson<int?>(json['cost']),
      partName: serializer.fromJson<String?>(json['partName']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bikeId': serializer.toJson<String>(bikeId),
      'categoryId': serializer.toJson<String>(categoryId),
      'date': serializer.toJson<DateTime>(date),
      'mileage': serializer.toJson<double?>(mileage),
      'workType': serializer.toJson<String>(
          $MaintenanceRecordsTable.$converterworkType.toJson(workType)),
      'shopName': serializer.toJson<String?>(shopName),
      'cost': serializer.toJson<int?>(cost),
      'partName': serializer.toJson<String?>(partName),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MaintenanceRecordRow copyWith(
          {String? id,
          String? bikeId,
          String? categoryId,
          DateTime? date,
          Value<double?> mileage = const Value.absent(),
          WorkType? workType,
          Value<String?> shopName = const Value.absent(),
          Value<int?> cost = const Value.absent(),
          Value<String?> partName = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      MaintenanceRecordRow(
        id: id ?? this.id,
        bikeId: bikeId ?? this.bikeId,
        categoryId: categoryId ?? this.categoryId,
        date: date ?? this.date,
        mileage: mileage.present ? mileage.value : this.mileage,
        workType: workType ?? this.workType,
        shopName: shopName.present ? shopName.value : this.shopName,
        cost: cost.present ? cost.value : this.cost,
        partName: partName.present ? partName.value : this.partName,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  MaintenanceRecordRow copyWithCompanion(MaintenanceRecordsCompanion data) {
    return MaintenanceRecordRow(
      id: data.id.present ? data.id.value : this.id,
      bikeId: data.bikeId.present ? data.bikeId.value : this.bikeId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      date: data.date.present ? data.date.value : this.date,
      mileage: data.mileage.present ? data.mileage.value : this.mileage,
      workType: data.workType.present ? data.workType.value : this.workType,
      shopName: data.shopName.present ? data.shopName.value : this.shopName,
      cost: data.cost.present ? data.cost.value : this.cost,
      partName: data.partName.present ? data.partName.value : this.partName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceRecordRow(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('mileage: $mileage, ')
          ..write('workType: $workType, ')
          ..write('shopName: $shopName, ')
          ..write('cost: $cost, ')
          ..write('partName: $partName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, bikeId, categoryId, date, mileage,
      workType, shopName, cost, partName, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceRecordRow &&
          other.id == this.id &&
          other.bikeId == this.bikeId &&
          other.categoryId == this.categoryId &&
          other.date == this.date &&
          other.mileage == this.mileage &&
          other.workType == this.workType &&
          other.shopName == this.shopName &&
          other.cost == this.cost &&
          other.partName == this.partName &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MaintenanceRecordsCompanion
    extends UpdateCompanion<MaintenanceRecordRow> {
  final Value<String> id;
  final Value<String> bikeId;
  final Value<String> categoryId;
  final Value<DateTime> date;
  final Value<double?> mileage;
  final Value<WorkType> workType;
  final Value<String?> shopName;
  final Value<int?> cost;
  final Value<String?> partName;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MaintenanceRecordsCompanion({
    this.id = const Value.absent(),
    this.bikeId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.date = const Value.absent(),
    this.mileage = const Value.absent(),
    this.workType = const Value.absent(),
    this.shopName = const Value.absent(),
    this.cost = const Value.absent(),
    this.partName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceRecordsCompanion.insert({
    required String id,
    required String bikeId,
    required String categoryId,
    required DateTime date,
    this.mileage = const Value.absent(),
    required WorkType workType,
    this.shopName = const Value.absent(),
    this.cost = const Value.absent(),
    this.partName = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        bikeId = Value(bikeId),
        categoryId = Value(categoryId),
        date = Value(date),
        workType = Value(workType),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<MaintenanceRecordRow> custom({
    Expression<String>? id,
    Expression<String>? bikeId,
    Expression<String>? categoryId,
    Expression<DateTime>? date,
    Expression<double>? mileage,
    Expression<String>? workType,
    Expression<String>? shopName,
    Expression<int>? cost,
    Expression<String>? partName,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bikeId != null) 'bike_id': bikeId,
      if (categoryId != null) 'category_id': categoryId,
      if (date != null) 'date': date,
      if (mileage != null) 'mileage': mileage,
      if (workType != null) 'work_type': workType,
      if (shopName != null) 'shop_name': shopName,
      if (cost != null) 'cost': cost,
      if (partName != null) 'part_name': partName,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceRecordsCompanion copyWith(
      {Value<String>? id,
      Value<String>? bikeId,
      Value<String>? categoryId,
      Value<DateTime>? date,
      Value<double?>? mileage,
      Value<WorkType>? workType,
      Value<String?>? shopName,
      Value<int?>? cost,
      Value<String?>? partName,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return MaintenanceRecordsCompanion(
      id: id ?? this.id,
      bikeId: bikeId ?? this.bikeId,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      mileage: mileage ?? this.mileage,
      workType: workType ?? this.workType,
      shopName: shopName ?? this.shopName,
      cost: cost ?? this.cost,
      partName: partName ?? this.partName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bikeId.present) {
      map['bike_id'] = Variable<String>(bikeId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (mileage.present) {
      map['mileage'] = Variable<double>(mileage.value);
    }
    if (workType.present) {
      map['work_type'] = Variable<String>(
          $MaintenanceRecordsTable.$converterworkType.toSql(workType.value));
    }
    if (shopName.present) {
      map['shop_name'] = Variable<String>(shopName.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (partName.present) {
      map['part_name'] = Variable<String>(partName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceRecordsCompanion(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('mileage: $mileage, ')
          ..write('workType: $workType, ')
          ..write('shopName: $shopName, ')
          ..write('cost: $cost, ')
          ..write('partName: $partName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceCommentsTable extends MaintenanceComments
    with TableInfo<$MaintenanceCommentsTable, MaintenanceCommentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceCommentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recordIdMeta =
      const VerificationMeta('recordId');
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
      'record_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES maintenance_records (id) ON DELETE CASCADE'));
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [recordId, body, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_comments';
  @override
  VerificationContext validateIntegrity(
      Insertable<MaintenanceCommentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('record_id')) {
      context.handle(_recordIdMeta,
          recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta));
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recordId};
  @override
  MaintenanceCommentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceCommentRow(
      recordId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}record_id'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $MaintenanceCommentsTable createAlias(String alias) {
    return $MaintenanceCommentsTable(attachedDatabase, alias);
  }
}

class MaintenanceCommentRow extends DataClass
    implements Insertable<MaintenanceCommentRow> {
  final String recordId;
  final String body;
  final DateTime updatedAt;
  const MaintenanceCommentRow(
      {required this.recordId, required this.body, required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['record_id'] = Variable<String>(recordId);
    map['body'] = Variable<String>(body);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MaintenanceCommentsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceCommentsCompanion(
      recordId: Value(recordId),
      body: Value(body),
      updatedAt: Value(updatedAt),
    );
  }

  factory MaintenanceCommentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceCommentRow(
      recordId: serializer.fromJson<String>(json['recordId']),
      body: serializer.fromJson<String>(json['body']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recordId': serializer.toJson<String>(recordId),
      'body': serializer.toJson<String>(body),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MaintenanceCommentRow copyWith(
          {String? recordId, String? body, DateTime? updatedAt}) =>
      MaintenanceCommentRow(
        recordId: recordId ?? this.recordId,
        body: body ?? this.body,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  MaintenanceCommentRow copyWithCompanion(MaintenanceCommentsCompanion data) {
    return MaintenanceCommentRow(
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      body: data.body.present ? data.body.value : this.body,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceCommentRow(')
          ..write('recordId: $recordId, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(recordId, body, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceCommentRow &&
          other.recordId == this.recordId &&
          other.body == this.body &&
          other.updatedAt == this.updatedAt);
}

class MaintenanceCommentsCompanion
    extends UpdateCompanion<MaintenanceCommentRow> {
  final Value<String> recordId;
  final Value<String> body;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MaintenanceCommentsCompanion({
    this.recordId = const Value.absent(),
    this.body = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceCommentsCompanion.insert({
    required String recordId,
    required String body,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : recordId = Value(recordId),
        body = Value(body),
        updatedAt = Value(updatedAt);
  static Insertable<MaintenanceCommentRow> custom({
    Expression<String>? recordId,
    Expression<String>? body,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recordId != null) 'record_id': recordId,
      if (body != null) 'body': body,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceCommentsCompanion copyWith(
      {Value<String>? recordId,
      Value<String>? body,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return MaintenanceCommentsCompanion(
      recordId: recordId ?? this.recordId,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceCommentsCompanion(')
          ..write('recordId: $recordId, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FuelRecordsTable extends FuelRecords
    with TableInfo<$FuelRecordsTable, FuelRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FuelRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bikeIdMeta = const VerificationMeta('bikeId');
  @override
  late final GeneratedColumn<String> bikeId = GeneratedColumn<String>(
      'bike_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES bikes (id) ON DELETE CASCADE'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _minuteOfDayMeta =
      const VerificationMeta('minuteOfDay');
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
      'minute_of_day', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _mileageMeta =
      const VerificationMeta('mileage');
  @override
  late final GeneratedColumn<double> mileage = GeneratedColumn<double>(
      'mileage', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _tripDistanceMeta =
      const VerificationMeta('tripDistance');
  @override
  late final GeneratedColumn<double> tripDistance = GeneratedColumn<double>(
      'trip_distance', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _isMileageEstimatedMeta =
      const VerificationMeta('isMileageEstimated');
  @override
  late final GeneratedColumn<bool> isMileageEstimated = GeneratedColumn<bool>(
      'is_mileage_estimated', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_mileage_estimated" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _litersMeta = const VerificationMeta('liters');
  @override
  late final GeneratedColumn<double> liters = GeneratedColumn<double>(
      'liters', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
      'cost', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _isFullTankMeta =
      const VerificationMeta('isFullTank');
  @override
  late final GeneratedColumn<bool> isFullTank = GeneratedColumn<bool>(
      'is_full_tank', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_full_tank" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        bikeId,
        date,
        minuteOfDay,
        mileage,
        tripDistance,
        isMileageEstimated,
        liters,
        cost,
        isFullTank,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fuel_records';
  @override
  VerificationContext validateIntegrity(Insertable<FuelRecordRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bike_id')) {
      context.handle(_bikeIdMeta,
          bikeId.isAcceptableOrUnknown(data['bike_id']!, _bikeIdMeta));
    } else if (isInserting) {
      context.missing(_bikeIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
          _minuteOfDayMeta,
          minuteOfDay.isAcceptableOrUnknown(
              data['minute_of_day']!, _minuteOfDayMeta));
    }
    if (data.containsKey('mileage')) {
      context.handle(_mileageMeta,
          mileage.isAcceptableOrUnknown(data['mileage']!, _mileageMeta));
    } else if (isInserting) {
      context.missing(_mileageMeta);
    }
    if (data.containsKey('trip_distance')) {
      context.handle(
          _tripDistanceMeta,
          tripDistance.isAcceptableOrUnknown(
              data['trip_distance']!, _tripDistanceMeta));
    }
    if (data.containsKey('is_mileage_estimated')) {
      context.handle(
          _isMileageEstimatedMeta,
          isMileageEstimated.isAcceptableOrUnknown(
              data['is_mileage_estimated']!, _isMileageEstimatedMeta));
    }
    if (data.containsKey('liters')) {
      context.handle(_litersMeta,
          liters.isAcceptableOrUnknown(data['liters']!, _litersMeta));
    } else if (isInserting) {
      context.missing(_litersMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(
          _costMeta, cost.isAcceptableOrUnknown(data['cost']!, _costMeta));
    }
    if (data.containsKey('is_full_tank')) {
      context.handle(
          _isFullTankMeta,
          isFullTank.isAcceptableOrUnknown(
              data['is_full_tank']!, _isFullTankMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FuelRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FuelRecordRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      bikeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bike_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      minuteOfDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}minute_of_day']),
      mileage: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}mileage'])!,
      tripDistance: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}trip_distance']),
      isMileageEstimated: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_mileage_estimated'])!,
      liters: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}liters'])!,
      cost: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cost']),
      isFullTank: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_full_tank'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $FuelRecordsTable createAlias(String alias) {
    return $FuelRecordsTable(attachedDatabase, alias);
  }
}

class FuelRecordRow extends DataClass implements Insertable<FuelRecordRow> {
  final String id;
  final String bikeId;
  final DateTime date;

  /// 給油した時刻（その日の 0 時からの分）。スキーマ 9 以前に保存した記録では空
  final int? minuteOfDay;

  /// 給油時のオドメーターの値（km）。オドメーターが 100 m の位まで表示する車両があるため、小数で持つ
  final double mileage;

  /// 前回の満タンから走った距離（km）。満タンからの距離で入力した満タンの記録だけが持つ。
  /// トリップメーターが 100 m の位まで表示するため、小数で持つ
  final double? tripDistance;

  /// mileage が、満タンからの距離で入力したときに本アプリが入れた推定値か
  final bool isMileageEstimated;
  final double liters;
  final int? cost;
  final bool isFullTank;
  final DateTime createdAt;
  final DateTime updatedAt;
  const FuelRecordRow(
      {required this.id,
      required this.bikeId,
      required this.date,
      this.minuteOfDay,
      required this.mileage,
      this.tripDistance,
      required this.isMileageEstimated,
      required this.liters,
      this.cost,
      required this.isFullTank,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bike_id'] = Variable<String>(bikeId);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || minuteOfDay != null) {
      map['minute_of_day'] = Variable<int>(minuteOfDay);
    }
    map['mileage'] = Variable<double>(mileage);
    if (!nullToAbsent || tripDistance != null) {
      map['trip_distance'] = Variable<double>(tripDistance);
    }
    map['is_mileage_estimated'] = Variable<bool>(isMileageEstimated);
    map['liters'] = Variable<double>(liters);
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    map['is_full_tank'] = Variable<bool>(isFullTank);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FuelRecordsCompanion toCompanion(bool nullToAbsent) {
    return FuelRecordsCompanion(
      id: Value(id),
      bikeId: Value(bikeId),
      date: Value(date),
      minuteOfDay: minuteOfDay == null && nullToAbsent
          ? const Value.absent()
          : Value(minuteOfDay),
      mileage: Value(mileage),
      tripDistance: tripDistance == null && nullToAbsent
          ? const Value.absent()
          : Value(tripDistance),
      isMileageEstimated: Value(isMileageEstimated),
      liters: Value(liters),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      isFullTank: Value(isFullTank),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory FuelRecordRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FuelRecordRow(
      id: serializer.fromJson<String>(json['id']),
      bikeId: serializer.fromJson<String>(json['bikeId']),
      date: serializer.fromJson<DateTime>(json['date']),
      minuteOfDay: serializer.fromJson<int?>(json['minuteOfDay']),
      mileage: serializer.fromJson<double>(json['mileage']),
      tripDistance: serializer.fromJson<double?>(json['tripDistance']),
      isMileageEstimated: serializer.fromJson<bool>(json['isMileageEstimated']),
      liters: serializer.fromJson<double>(json['liters']),
      cost: serializer.fromJson<int?>(json['cost']),
      isFullTank: serializer.fromJson<bool>(json['isFullTank']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bikeId': serializer.toJson<String>(bikeId),
      'date': serializer.toJson<DateTime>(date),
      'minuteOfDay': serializer.toJson<int?>(minuteOfDay),
      'mileage': serializer.toJson<double>(mileage),
      'tripDistance': serializer.toJson<double?>(tripDistance),
      'isMileageEstimated': serializer.toJson<bool>(isMileageEstimated),
      'liters': serializer.toJson<double>(liters),
      'cost': serializer.toJson<int?>(cost),
      'isFullTank': serializer.toJson<bool>(isFullTank),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FuelRecordRow copyWith(
          {String? id,
          String? bikeId,
          DateTime? date,
          Value<int?> minuteOfDay = const Value.absent(),
          double? mileage,
          Value<double?> tripDistance = const Value.absent(),
          bool? isMileageEstimated,
          double? liters,
          Value<int?> cost = const Value.absent(),
          bool? isFullTank,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      FuelRecordRow(
        id: id ?? this.id,
        bikeId: bikeId ?? this.bikeId,
        date: date ?? this.date,
        minuteOfDay: minuteOfDay.present ? minuteOfDay.value : this.minuteOfDay,
        mileage: mileage ?? this.mileage,
        tripDistance:
            tripDistance.present ? tripDistance.value : this.tripDistance,
        isMileageEstimated: isMileageEstimated ?? this.isMileageEstimated,
        liters: liters ?? this.liters,
        cost: cost.present ? cost.value : this.cost,
        isFullTank: isFullTank ?? this.isFullTank,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  FuelRecordRow copyWithCompanion(FuelRecordsCompanion data) {
    return FuelRecordRow(
      id: data.id.present ? data.id.value : this.id,
      bikeId: data.bikeId.present ? data.bikeId.value : this.bikeId,
      date: data.date.present ? data.date.value : this.date,
      minuteOfDay:
          data.minuteOfDay.present ? data.minuteOfDay.value : this.minuteOfDay,
      mileage: data.mileage.present ? data.mileage.value : this.mileage,
      tripDistance: data.tripDistance.present
          ? data.tripDistance.value
          : this.tripDistance,
      isMileageEstimated: data.isMileageEstimated.present
          ? data.isMileageEstimated.value
          : this.isMileageEstimated,
      liters: data.liters.present ? data.liters.value : this.liters,
      cost: data.cost.present ? data.cost.value : this.cost,
      isFullTank:
          data.isFullTank.present ? data.isFullTank.value : this.isFullTank,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FuelRecordRow(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('date: $date, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('mileage: $mileage, ')
          ..write('tripDistance: $tripDistance, ')
          ..write('isMileageEstimated: $isMileageEstimated, ')
          ..write('liters: $liters, ')
          ..write('cost: $cost, ')
          ..write('isFullTank: $isFullTank, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      bikeId,
      date,
      minuteOfDay,
      mileage,
      tripDistance,
      isMileageEstimated,
      liters,
      cost,
      isFullTank,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FuelRecordRow &&
          other.id == this.id &&
          other.bikeId == this.bikeId &&
          other.date == this.date &&
          other.minuteOfDay == this.minuteOfDay &&
          other.mileage == this.mileage &&
          other.tripDistance == this.tripDistance &&
          other.isMileageEstimated == this.isMileageEstimated &&
          other.liters == this.liters &&
          other.cost == this.cost &&
          other.isFullTank == this.isFullTank &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class FuelRecordsCompanion extends UpdateCompanion<FuelRecordRow> {
  final Value<String> id;
  final Value<String> bikeId;
  final Value<DateTime> date;
  final Value<int?> minuteOfDay;
  final Value<double> mileage;
  final Value<double?> tripDistance;
  final Value<bool> isMileageEstimated;
  final Value<double> liters;
  final Value<int?> cost;
  final Value<bool> isFullTank;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const FuelRecordsCompanion({
    this.id = const Value.absent(),
    this.bikeId = const Value.absent(),
    this.date = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.mileage = const Value.absent(),
    this.tripDistance = const Value.absent(),
    this.isMileageEstimated = const Value.absent(),
    this.liters = const Value.absent(),
    this.cost = const Value.absent(),
    this.isFullTank = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FuelRecordsCompanion.insert({
    required String id,
    required String bikeId,
    required DateTime date,
    this.minuteOfDay = const Value.absent(),
    required double mileage,
    this.tripDistance = const Value.absent(),
    this.isMileageEstimated = const Value.absent(),
    required double liters,
    this.cost = const Value.absent(),
    this.isFullTank = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        bikeId = Value(bikeId),
        date = Value(date),
        mileage = Value(mileage),
        liters = Value(liters),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<FuelRecordRow> custom({
    Expression<String>? id,
    Expression<String>? bikeId,
    Expression<DateTime>? date,
    Expression<int>? minuteOfDay,
    Expression<double>? mileage,
    Expression<double>? tripDistance,
    Expression<bool>? isMileageEstimated,
    Expression<double>? liters,
    Expression<int>? cost,
    Expression<bool>? isFullTank,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bikeId != null) 'bike_id': bikeId,
      if (date != null) 'date': date,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
      if (mileage != null) 'mileage': mileage,
      if (tripDistance != null) 'trip_distance': tripDistance,
      if (isMileageEstimated != null)
        'is_mileage_estimated': isMileageEstimated,
      if (liters != null) 'liters': liters,
      if (cost != null) 'cost': cost,
      if (isFullTank != null) 'is_full_tank': isFullTank,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FuelRecordsCompanion copyWith(
      {Value<String>? id,
      Value<String>? bikeId,
      Value<DateTime>? date,
      Value<int?>? minuteOfDay,
      Value<double>? mileage,
      Value<double?>? tripDistance,
      Value<bool>? isMileageEstimated,
      Value<double>? liters,
      Value<int?>? cost,
      Value<bool>? isFullTank,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return FuelRecordsCompanion(
      id: id ?? this.id,
      bikeId: bikeId ?? this.bikeId,
      date: date ?? this.date,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
      mileage: mileage ?? this.mileage,
      tripDistance: tripDistance ?? this.tripDistance,
      isMileageEstimated: isMileageEstimated ?? this.isMileageEstimated,
      liters: liters ?? this.liters,
      cost: cost ?? this.cost,
      isFullTank: isFullTank ?? this.isFullTank,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bikeId.present) {
      map['bike_id'] = Variable<String>(bikeId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    if (mileage.present) {
      map['mileage'] = Variable<double>(mileage.value);
    }
    if (tripDistance.present) {
      map['trip_distance'] = Variable<double>(tripDistance.value);
    }
    if (isMileageEstimated.present) {
      map['is_mileage_estimated'] = Variable<bool>(isMileageEstimated.value);
    }
    if (liters.present) {
      map['liters'] = Variable<double>(liters.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (isFullTank.present) {
      map['is_full_tank'] = Variable<bool>(isFullTank.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FuelRecordsCompanion(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('date: $date, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('mileage: $mileage, ')
          ..write('tripDistance: $tripDistance, ')
          ..write('isMileageEstimated: $isMileageEstimated, ')
          ..write('liters: $liters, ')
          ..write('cost: $cost, ')
          ..write('isFullTank: $isFullTank, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MileageOverduesTable extends MileageOverdues
    with TableInfo<$MileageOverduesTable, MileageOverdueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MileageOverduesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bikeIdMeta = const VerificationMeta('bikeId');
  @override
  late final GeneratedColumn<String> bikeId = GeneratedColumn<String>(
      'bike_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES bikes (id) ON DELETE CASCADE'));
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES maintenance_categories (id) ON DELETE CASCADE'));
  static const VerificationMeta _sinceMeta = const VerificationMeta('since');
  @override
  late final GeneratedColumn<DateTime> since = GeneratedColumn<DateTime>(
      'since', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _acknowledgedMeta =
      const VerificationMeta('acknowledged');
  @override
  late final GeneratedColumn<bool> acknowledged = GeneratedColumn<bool>(
      'acknowledged', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("acknowledged" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [bikeId, categoryId, since, acknowledged];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mileage_overdues';
  @override
  VerificationContext validateIntegrity(Insertable<MileageOverdueRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bike_id')) {
      context.handle(_bikeIdMeta,
          bikeId.isAcceptableOrUnknown(data['bike_id']!, _bikeIdMeta));
    } else if (isInserting) {
      context.missing(_bikeIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('since')) {
      context.handle(
          _sinceMeta, since.isAcceptableOrUnknown(data['since']!, _sinceMeta));
    } else if (isInserting) {
      context.missing(_sinceMeta);
    }
    if (data.containsKey('acknowledged')) {
      context.handle(
          _acknowledgedMeta,
          acknowledged.isAcceptableOrUnknown(
              data['acknowledged']!, _acknowledgedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bikeId, categoryId};
  @override
  MileageOverdueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MileageOverdueRow(
      bikeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bike_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      since: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}since'])!,
      acknowledged: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}acknowledged'])!,
    );
  }

  @override
  $MileageOverduesTable createAlias(String alias) {
    return $MileageOverduesTable(attachedDatabase, alias);
  }
}

class MileageOverdueRow extends DataClass
    implements Insertable<MileageOverdueRow> {
  final String bikeId;
  final String categoryId;
  final DateTime since;

  /// 利用者がホームのお知らせで「確認した」を押したか。押すまでお知らせを出し続ける
  final bool acknowledged;
  const MileageOverdueRow(
      {required this.bikeId,
      required this.categoryId,
      required this.since,
      required this.acknowledged});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bike_id'] = Variable<String>(bikeId);
    map['category_id'] = Variable<String>(categoryId);
    map['since'] = Variable<DateTime>(since);
    map['acknowledged'] = Variable<bool>(acknowledged);
    return map;
  }

  MileageOverduesCompanion toCompanion(bool nullToAbsent) {
    return MileageOverduesCompanion(
      bikeId: Value(bikeId),
      categoryId: Value(categoryId),
      since: Value(since),
      acknowledged: Value(acknowledged),
    );
  }

  factory MileageOverdueRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MileageOverdueRow(
      bikeId: serializer.fromJson<String>(json['bikeId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      since: serializer.fromJson<DateTime>(json['since']),
      acknowledged: serializer.fromJson<bool>(json['acknowledged']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bikeId': serializer.toJson<String>(bikeId),
      'categoryId': serializer.toJson<String>(categoryId),
      'since': serializer.toJson<DateTime>(since),
      'acknowledged': serializer.toJson<bool>(acknowledged),
    };
  }

  MileageOverdueRow copyWith(
          {String? bikeId,
          String? categoryId,
          DateTime? since,
          bool? acknowledged}) =>
      MileageOverdueRow(
        bikeId: bikeId ?? this.bikeId,
        categoryId: categoryId ?? this.categoryId,
        since: since ?? this.since,
        acknowledged: acknowledged ?? this.acknowledged,
      );
  MileageOverdueRow copyWithCompanion(MileageOverduesCompanion data) {
    return MileageOverdueRow(
      bikeId: data.bikeId.present ? data.bikeId.value : this.bikeId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      since: data.since.present ? data.since.value : this.since,
      acknowledged: data.acknowledged.present
          ? data.acknowledged.value
          : this.acknowledged,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MileageOverdueRow(')
          ..write('bikeId: $bikeId, ')
          ..write('categoryId: $categoryId, ')
          ..write('since: $since, ')
          ..write('acknowledged: $acknowledged')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bikeId, categoryId, since, acknowledged);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MileageOverdueRow &&
          other.bikeId == this.bikeId &&
          other.categoryId == this.categoryId &&
          other.since == this.since &&
          other.acknowledged == this.acknowledged);
}

class MileageOverduesCompanion extends UpdateCompanion<MileageOverdueRow> {
  final Value<String> bikeId;
  final Value<String> categoryId;
  final Value<DateTime> since;
  final Value<bool> acknowledged;
  final Value<int> rowid;
  const MileageOverduesCompanion({
    this.bikeId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.since = const Value.absent(),
    this.acknowledged = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MileageOverduesCompanion.insert({
    required String bikeId,
    required String categoryId,
    required DateTime since,
    this.acknowledged = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : bikeId = Value(bikeId),
        categoryId = Value(categoryId),
        since = Value(since);
  static Insertable<MileageOverdueRow> custom({
    Expression<String>? bikeId,
    Expression<String>? categoryId,
    Expression<DateTime>? since,
    Expression<bool>? acknowledged,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bikeId != null) 'bike_id': bikeId,
      if (categoryId != null) 'category_id': categoryId,
      if (since != null) 'since': since,
      if (acknowledged != null) 'acknowledged': acknowledged,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MileageOverduesCompanion copyWith(
      {Value<String>? bikeId,
      Value<String>? categoryId,
      Value<DateTime>? since,
      Value<bool>? acknowledged,
      Value<int>? rowid}) {
    return MileageOverduesCompanion(
      bikeId: bikeId ?? this.bikeId,
      categoryId: categoryId ?? this.categoryId,
      since: since ?? this.since,
      acknowledged: acknowledged ?? this.acknowledged,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bikeId.present) {
      map['bike_id'] = Variable<String>(bikeId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (since.present) {
      map['since'] = Variable<DateTime>(since.value);
    }
    if (acknowledged.present) {
      map['acknowledged'] = Variable<bool>(acknowledged.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MileageOverduesCompanion(')
          ..write('bikeId: $bikeId, ')
          ..write('categoryId: $categoryId, ')
          ..write('since: $since, ')
          ..write('acknowledged: $acknowledged, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RideLogsTable extends RideLogs
    with TableInfo<$RideLogsTable, RideLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RideLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bikeIdMeta = const VerificationMeta('bikeId');
  @override
  late final GeneratedColumn<String> bikeId = GeneratedColumn<String>(
      'bike_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES bikes (id) ON DELETE CASCADE'));
  @override
  late final GeneratedColumnWithTypeConverter<RideStatus, String> status =
      GeneratedColumn<String>('status', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<RideStatus>($RideLogsTable.$converterstatus);
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
      'started_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _departedAtMeta =
      const VerificationMeta('departedAt');
  @override
  late final GeneratedColumn<DateTime> departedAt = GeneratedColumn<DateTime>(
      'departed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _endedAtMeta =
      const VerificationMeta('endedAt');
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
      'ended_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _distanceMetersMeta =
      const VerificationMeta('distanceMeters');
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
      'distance_meters', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _addedKmMeta =
      const VerificationMeta('addedKm');
  @override
  late final GeneratedColumn<double> addedKm = GeneratedColumn<double>(
      'added_km', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _mileageAtEndMeta =
      const VerificationMeta('mileageAtEnd');
  @override
  late final GeneratedColumn<double> mileageAtEnd = GeneratedColumn<double>(
      'mileage_at_end', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        bikeId,
        status,
        startedAt,
        departedAt,
        endedAt,
        distanceMeters,
        addedKm,
        mileageAtEnd,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ride_logs';
  @override
  VerificationContext validateIntegrity(Insertable<RideLogRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bike_id')) {
      context.handle(_bikeIdMeta,
          bikeId.isAcceptableOrUnknown(data['bike_id']!, _bikeIdMeta));
    } else if (isInserting) {
      context.missing(_bikeIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('departed_at')) {
      context.handle(
          _departedAtMeta,
          departedAt.isAcceptableOrUnknown(
              data['departed_at']!, _departedAtMeta));
    }
    if (data.containsKey('ended_at')) {
      context.handle(_endedAtMeta,
          endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta));
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
          _distanceMetersMeta,
          distanceMeters.isAcceptableOrUnknown(
              data['distance_meters']!, _distanceMetersMeta));
    }
    if (data.containsKey('added_km')) {
      context.handle(_addedKmMeta,
          addedKm.isAcceptableOrUnknown(data['added_km']!, _addedKmMeta));
    }
    if (data.containsKey('mileage_at_end')) {
      context.handle(
          _mileageAtEndMeta,
          mileageAtEnd.isAcceptableOrUnknown(
              data['mileage_at_end']!, _mileageAtEndMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RideLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RideLogRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      bikeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bike_id'])!,
      status: $RideLogsTable.$converterstatus.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!),
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}started_at'])!,
      departedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}departed_at']),
      endedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}ended_at']),
      distanceMeters: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}distance_meters'])!,
      addedKm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}added_km']),
      mileageAtEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}mileage_at_end']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $RideLogsTable createAlias(String alias) {
    return $RideLogsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RideStatus, String, String> $converterstatus =
      const EnumNameConverter<RideStatus>(RideStatus.values);
}

class RideLogRow extends DataClass implements Insertable<RideLogRow> {
  final String id;
  final String bikeId;
  final RideStatus status;
  final DateTime startedAt;

  /// 走り出したと判定した日時。判定するまでは null
  final DateTime? departedAt;
  final DateTime? endedAt;
  final double distanceMeters;

  /// 保存したときにバイクの走行距離へ足した距離（km）。移動ログを消したときに引くために持つ
  final double? addedKm;

  /// 保存した時点のバイクの走行距離（km）
  final double? mileageAtEnd;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RideLogRow(
      {required this.id,
      required this.bikeId,
      required this.status,
      required this.startedAt,
      this.departedAt,
      this.endedAt,
      required this.distanceMeters,
      this.addedKm,
      this.mileageAtEnd,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bike_id'] = Variable<String>(bikeId);
    {
      map['status'] =
          Variable<String>($RideLogsTable.$converterstatus.toSql(status));
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || departedAt != null) {
      map['departed_at'] = Variable<DateTime>(departedAt);
    }
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['distance_meters'] = Variable<double>(distanceMeters);
    if (!nullToAbsent || addedKm != null) {
      map['added_km'] = Variable<double>(addedKm);
    }
    if (!nullToAbsent || mileageAtEnd != null) {
      map['mileage_at_end'] = Variable<double>(mileageAtEnd);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RideLogsCompanion toCompanion(bool nullToAbsent) {
    return RideLogsCompanion(
      id: Value(id),
      bikeId: Value(bikeId),
      status: Value(status),
      startedAt: Value(startedAt),
      departedAt: departedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(departedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      distanceMeters: Value(distanceMeters),
      addedKm: addedKm == null && nullToAbsent
          ? const Value.absent()
          : Value(addedKm),
      mileageAtEnd: mileageAtEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(mileageAtEnd),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RideLogRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RideLogRow(
      id: serializer.fromJson<String>(json['id']),
      bikeId: serializer.fromJson<String>(json['bikeId']),
      status: $RideLogsTable.$converterstatus
          .fromJson(serializer.fromJson<String>(json['status'])),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      departedAt: serializer.fromJson<DateTime?>(json['departedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      distanceMeters: serializer.fromJson<double>(json['distanceMeters']),
      addedKm: serializer.fromJson<double?>(json['addedKm']),
      mileageAtEnd: serializer.fromJson<double?>(json['mileageAtEnd']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bikeId': serializer.toJson<String>(bikeId),
      'status': serializer
          .toJson<String>($RideLogsTable.$converterstatus.toJson(status)),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'departedAt': serializer.toJson<DateTime?>(departedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'distanceMeters': serializer.toJson<double>(distanceMeters),
      'addedKm': serializer.toJson<double?>(addedKm),
      'mileageAtEnd': serializer.toJson<double?>(mileageAtEnd),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RideLogRow copyWith(
          {String? id,
          String? bikeId,
          RideStatus? status,
          DateTime? startedAt,
          Value<DateTime?> departedAt = const Value.absent(),
          Value<DateTime?> endedAt = const Value.absent(),
          double? distanceMeters,
          Value<double?> addedKm = const Value.absent(),
          Value<double?> mileageAtEnd = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      RideLogRow(
        id: id ?? this.id,
        bikeId: bikeId ?? this.bikeId,
        status: status ?? this.status,
        startedAt: startedAt ?? this.startedAt,
        departedAt: departedAt.present ? departedAt.value : this.departedAt,
        endedAt: endedAt.present ? endedAt.value : this.endedAt,
        distanceMeters: distanceMeters ?? this.distanceMeters,
        addedKm: addedKm.present ? addedKm.value : this.addedKm,
        mileageAtEnd:
            mileageAtEnd.present ? mileageAtEnd.value : this.mileageAtEnd,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  RideLogRow copyWithCompanion(RideLogsCompanion data) {
    return RideLogRow(
      id: data.id.present ? data.id.value : this.id,
      bikeId: data.bikeId.present ? data.bikeId.value : this.bikeId,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      departedAt:
          data.departedAt.present ? data.departedAt.value : this.departedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      addedKm: data.addedKm.present ? data.addedKm.value : this.addedKm,
      mileageAtEnd: data.mileageAtEnd.present
          ? data.mileageAtEnd.value
          : this.mileageAtEnd,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RideLogRow(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('departedAt: $departedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('addedKm: $addedKm, ')
          ..write('mileageAtEnd: $mileageAtEnd, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, bikeId, status, startedAt, departedAt,
      endedAt, distanceMeters, addedKm, mileageAtEnd, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RideLogRow &&
          other.id == this.id &&
          other.bikeId == this.bikeId &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.departedAt == this.departedAt &&
          other.endedAt == this.endedAt &&
          other.distanceMeters == this.distanceMeters &&
          other.addedKm == this.addedKm &&
          other.mileageAtEnd == this.mileageAtEnd &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RideLogsCompanion extends UpdateCompanion<RideLogRow> {
  final Value<String> id;
  final Value<String> bikeId;
  final Value<RideStatus> status;
  final Value<DateTime> startedAt;
  final Value<DateTime?> departedAt;
  final Value<DateTime?> endedAt;
  final Value<double> distanceMeters;
  final Value<double?> addedKm;
  final Value<double?> mileageAtEnd;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RideLogsCompanion({
    this.id = const Value.absent(),
    this.bikeId = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.departedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.addedKm = const Value.absent(),
    this.mileageAtEnd = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RideLogsCompanion.insert({
    required String id,
    required String bikeId,
    required RideStatus status,
    required DateTime startedAt,
    this.departedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.addedKm = const Value.absent(),
    this.mileageAtEnd = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        bikeId = Value(bikeId),
        status = Value(status),
        startedAt = Value(startedAt),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<RideLogRow> custom({
    Expression<String>? id,
    Expression<String>? bikeId,
    Expression<String>? status,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? departedAt,
    Expression<DateTime>? endedAt,
    Expression<double>? distanceMeters,
    Expression<double>? addedKm,
    Expression<double>? mileageAtEnd,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bikeId != null) 'bike_id': bikeId,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (departedAt != null) 'departed_at': departedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (addedKm != null) 'added_km': addedKm,
      if (mileageAtEnd != null) 'mileage_at_end': mileageAtEnd,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RideLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? bikeId,
      Value<RideStatus>? status,
      Value<DateTime>? startedAt,
      Value<DateTime?>? departedAt,
      Value<DateTime?>? endedAt,
      Value<double>? distanceMeters,
      Value<double?>? addedKm,
      Value<double?>? mileageAtEnd,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return RideLogsCompanion(
      id: id ?? this.id,
      bikeId: bikeId ?? this.bikeId,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      departedAt: departedAt ?? this.departedAt,
      endedAt: endedAt ?? this.endedAt,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      addedKm: addedKm ?? this.addedKm,
      mileageAtEnd: mileageAtEnd ?? this.mileageAtEnd,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bikeId.present) {
      map['bike_id'] = Variable<String>(bikeId.value);
    }
    if (status.present) {
      map['status'] =
          Variable<String>($RideLogsTable.$converterstatus.toSql(status.value));
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (departedAt.present) {
      map['departed_at'] = Variable<DateTime>(departedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (addedKm.present) {
      map['added_km'] = Variable<double>(addedKm.value);
    }
    if (mileageAtEnd.present) {
      map['mileage_at_end'] = Variable<double>(mileageAtEnd.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RideLogsCompanion(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('departedAt: $departedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('addedKm: $addedKm, ')
          ..write('mileageAtEnd: $mileageAtEnd, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RidePointsTable extends RidePoints
    with TableInfo<$RidePointsTable, RidePointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RidePointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _rideLogIdMeta =
      const VerificationMeta('rideLogId');
  @override
  late final GeneratedColumn<String> rideLogId = GeneratedColumn<String>(
      'ride_log_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES ride_logs (id) ON DELETE CASCADE'));
  static const VerificationMeta _recordedAtMeta =
      const VerificationMeta('recordedAt');
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
      'recorded_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _latitudeMeta =
      const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
      'latitude', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _longitudeMeta =
      const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
      'longitude', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _accuracyMeta =
      const VerificationMeta('accuracy');
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
      'accuracy', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _afterGapMeta =
      const VerificationMeta('afterGap');
  @override
  late final GeneratedColumn<bool> afterGap = GeneratedColumn<bool>(
      'after_gap', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("after_gap" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, rideLogId, recordedAt, latitude, longitude, accuracy, afterGap];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ride_points';
  @override
  VerificationContext validateIntegrity(Insertable<RidePointRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ride_log_id')) {
      context.handle(
          _rideLogIdMeta,
          rideLogId.isAcceptableOrUnknown(
              data['ride_log_id']!, _rideLogIdMeta));
    } else if (isInserting) {
      context.missing(_rideLogIdMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
          _recordedAtMeta,
          recordedAt.isAcceptableOrUnknown(
              data['recorded_at']!, _recordedAtMeta));
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(_latitudeMeta,
          latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(_longitudeMeta,
          longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('accuracy')) {
      context.handle(_accuracyMeta,
          accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta));
    } else if (isInserting) {
      context.missing(_accuracyMeta);
    }
    if (data.containsKey('after_gap')) {
      context.handle(_afterGapMeta,
          afterGap.isAcceptableOrUnknown(data['after_gap']!, _afterGapMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RidePointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RidePointRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      rideLogId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ride_log_id'])!,
      recordedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}recorded_at'])!,
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitude'])!,
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitude'])!,
      accuracy: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}accuracy'])!,
      afterGap: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}after_gap'])!,
    );
  }

  @override
  $RidePointsTable createAlias(String alias) {
    return $RidePointsTable(attachedDatabase, alias);
  }
}

class RidePointRow extends DataClass implements Insertable<RidePointRow> {
  final int id;
  final String rideLogId;
  final DateTime recordedAt;
  final double latitude;
  final double longitude;
  final double accuracy;

  /// 記録が途切れたあとの最初の点か。直前の点からは直線で結んで距離に足す
  final bool afterGap;
  const RidePointRow(
      {required this.id,
      required this.rideLogId,
      required this.recordedAt,
      required this.latitude,
      required this.longitude,
      required this.accuracy,
      required this.afterGap});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ride_log_id'] = Variable<String>(rideLogId);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['accuracy'] = Variable<double>(accuracy);
    map['after_gap'] = Variable<bool>(afterGap);
    return map;
  }

  RidePointsCompanion toCompanion(bool nullToAbsent) {
    return RidePointsCompanion(
      id: Value(id),
      rideLogId: Value(rideLogId),
      recordedAt: Value(recordedAt),
      latitude: Value(latitude),
      longitude: Value(longitude),
      accuracy: Value(accuracy),
      afterGap: Value(afterGap),
    );
  }

  factory RidePointRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RidePointRow(
      id: serializer.fromJson<int>(json['id']),
      rideLogId: serializer.fromJson<String>(json['rideLogId']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      accuracy: serializer.fromJson<double>(json['accuracy']),
      afterGap: serializer.fromJson<bool>(json['afterGap']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'rideLogId': serializer.toJson<String>(rideLogId),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'accuracy': serializer.toJson<double>(accuracy),
      'afterGap': serializer.toJson<bool>(afterGap),
    };
  }

  RidePointRow copyWith(
          {int? id,
          String? rideLogId,
          DateTime? recordedAt,
          double? latitude,
          double? longitude,
          double? accuracy,
          bool? afterGap}) =>
      RidePointRow(
        id: id ?? this.id,
        rideLogId: rideLogId ?? this.rideLogId,
        recordedAt: recordedAt ?? this.recordedAt,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        accuracy: accuracy ?? this.accuracy,
        afterGap: afterGap ?? this.afterGap,
      );
  RidePointRow copyWithCompanion(RidePointsCompanion data) {
    return RidePointRow(
      id: data.id.present ? data.id.value : this.id,
      rideLogId: data.rideLogId.present ? data.rideLogId.value : this.rideLogId,
      recordedAt:
          data.recordedAt.present ? data.recordedAt.value : this.recordedAt,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      afterGap: data.afterGap.present ? data.afterGap.value : this.afterGap,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RidePointRow(')
          ..write('id: $id, ')
          ..write('rideLogId: $rideLogId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('afterGap: $afterGap')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, rideLogId, recordedAt, latitude, longitude, accuracy, afterGap);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RidePointRow &&
          other.id == this.id &&
          other.rideLogId == this.rideLogId &&
          other.recordedAt == this.recordedAt &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracy == this.accuracy &&
          other.afterGap == this.afterGap);
}

class RidePointsCompanion extends UpdateCompanion<RidePointRow> {
  final Value<int> id;
  final Value<String> rideLogId;
  final Value<DateTime> recordedAt;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> accuracy;
  final Value<bool> afterGap;
  const RidePointsCompanion({
    this.id = const Value.absent(),
    this.rideLogId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.afterGap = const Value.absent(),
  });
  RidePointsCompanion.insert({
    this.id = const Value.absent(),
    required String rideLogId,
    required DateTime recordedAt,
    required double latitude,
    required double longitude,
    required double accuracy,
    this.afterGap = const Value.absent(),
  })  : rideLogId = Value(rideLogId),
        recordedAt = Value(recordedAt),
        latitude = Value(latitude),
        longitude = Value(longitude),
        accuracy = Value(accuracy);
  static Insertable<RidePointRow> custom({
    Expression<int>? id,
    Expression<String>? rideLogId,
    Expression<DateTime>? recordedAt,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracy,
    Expression<bool>? afterGap,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rideLogId != null) 'ride_log_id': rideLogId,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracy != null) 'accuracy': accuracy,
      if (afterGap != null) 'after_gap': afterGap,
    });
  }

  RidePointsCompanion copyWith(
      {Value<int>? id,
      Value<String>? rideLogId,
      Value<DateTime>? recordedAt,
      Value<double>? latitude,
      Value<double>? longitude,
      Value<double>? accuracy,
      Value<bool>? afterGap}) {
    return RidePointsCompanion(
      id: id ?? this.id,
      rideLogId: rideLogId ?? this.rideLogId,
      recordedAt: recordedAt ?? this.recordedAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
      afterGap: afterGap ?? this.afterGap,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (rideLogId.present) {
      map['ride_log_id'] = Variable<String>(rideLogId.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    if (afterGap.present) {
      map['after_gap'] = Variable<bool>(afterGap.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RidePointsCompanion(')
          ..write('id: $id, ')
          ..write('rideLogId: $rideLogId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('afterGap: $afterGap')
          ..write(')'))
        .toString();
  }
}

class $RideStopsTable extends RideStops
    with TableInfo<$RideStopsTable, RideStopRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RideStopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _rideLogIdMeta =
      const VerificationMeta('rideLogId');
  @override
  late final GeneratedColumn<String> rideLogId = GeneratedColumn<String>(
      'ride_log_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES ride_logs (id) ON DELETE CASCADE'));
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
      'started_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endedAtMeta =
      const VerificationMeta('endedAt');
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
      'ended_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _latitudeMeta =
      const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
      'latitude', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _longitudeMeta =
      const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
      'longitude', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
      'memo', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns =>
      [id, rideLogId, startedAt, endedAt, latitude, longitude, memo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ride_stops';
  @override
  VerificationContext validateIntegrity(Insertable<RideStopRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ride_log_id')) {
      context.handle(
          _rideLogIdMeta,
          rideLogId.isAcceptableOrUnknown(
              data['ride_log_id']!, _rideLogIdMeta));
    } else if (isInserting) {
      context.missing(_rideLogIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(_endedAtMeta,
          endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta));
    }
    if (data.containsKey('latitude')) {
      context.handle(_latitudeMeta,
          latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(_longitudeMeta,
          longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('memo')) {
      context.handle(
          _memoMeta, memo.isAcceptableOrUnknown(data['memo']!, _memoMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RideStopRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RideStopRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      rideLogId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ride_log_id'])!,
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}started_at'])!,
      endedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}ended_at']),
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitude'])!,
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitude'])!,
      memo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}memo'])!,
    );
  }

  @override
  $RideStopsTable createAlias(String alias) {
    return $RideStopsTable(attachedDatabase, alias);
  }
}

class RideStopRow extends DataClass implements Insertable<RideStopRow> {
  final int id;
  final String rideLogId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final double latitude;
  final double longitude;

  /// 利用者がその停車に付けたメモ（立ち寄った店の名前など）。付けていなければ空文字
  final String memo;
  const RideStopRow(
      {required this.id,
      required this.rideLogId,
      required this.startedAt,
      this.endedAt,
      required this.latitude,
      required this.longitude,
      required this.memo});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ride_log_id'] = Variable<String>(rideLogId);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['memo'] = Variable<String>(memo);
    return map;
  }

  RideStopsCompanion toCompanion(bool nullToAbsent) {
    return RideStopsCompanion(
      id: Value(id),
      rideLogId: Value(rideLogId),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      latitude: Value(latitude),
      longitude: Value(longitude),
      memo: Value(memo),
    );
  }

  factory RideStopRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RideStopRow(
      id: serializer.fromJson<int>(json['id']),
      rideLogId: serializer.fromJson<String>(json['rideLogId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      memo: serializer.fromJson<String>(json['memo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'rideLogId': serializer.toJson<String>(rideLogId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'memo': serializer.toJson<String>(memo),
    };
  }

  RideStopRow copyWith(
          {int? id,
          String? rideLogId,
          DateTime? startedAt,
          Value<DateTime?> endedAt = const Value.absent(),
          double? latitude,
          double? longitude,
          String? memo}) =>
      RideStopRow(
        id: id ?? this.id,
        rideLogId: rideLogId ?? this.rideLogId,
        startedAt: startedAt ?? this.startedAt,
        endedAt: endedAt.present ? endedAt.value : this.endedAt,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        memo: memo ?? this.memo,
      );
  RideStopRow copyWithCompanion(RideStopsCompanion data) {
    return RideStopRow(
      id: data.id.present ? data.id.value : this.id,
      rideLogId: data.rideLogId.present ? data.rideLogId.value : this.rideLogId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      memo: data.memo.present ? data.memo.value : this.memo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RideStopRow(')
          ..write('id: $id, ')
          ..write('rideLogId: $rideLogId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('memo: $memo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, rideLogId, startedAt, endedAt, latitude, longitude, memo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RideStopRow &&
          other.id == this.id &&
          other.rideLogId == this.rideLogId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.memo == this.memo);
}

class RideStopsCompanion extends UpdateCompanion<RideStopRow> {
  final Value<int> id;
  final Value<String> rideLogId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String> memo;
  const RideStopsCompanion({
    this.id = const Value.absent(),
    this.rideLogId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.memo = const Value.absent(),
  });
  RideStopsCompanion.insert({
    this.id = const Value.absent(),
    required String rideLogId,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    required double latitude,
    required double longitude,
    this.memo = const Value.absent(),
  })  : rideLogId = Value(rideLogId),
        startedAt = Value(startedAt),
        latitude = Value(latitude),
        longitude = Value(longitude);
  static Insertable<RideStopRow> custom({
    Expression<int>? id,
    Expression<String>? rideLogId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? memo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rideLogId != null) 'ride_log_id': rideLogId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (memo != null) 'memo': memo,
    });
  }

  RideStopsCompanion copyWith(
      {Value<int>? id,
      Value<String>? rideLogId,
      Value<DateTime>? startedAt,
      Value<DateTime?>? endedAt,
      Value<double>? latitude,
      Value<double>? longitude,
      Value<String>? memo}) {
    return RideStopsCompanion(
      id: id ?? this.id,
      rideLogId: rideLogId ?? this.rideLogId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      memo: memo ?? this.memo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (rideLogId.present) {
      map['ride_log_id'] = Variable<String>(rideLogId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RideStopsCompanion(')
          ..write('id: $id, ')
          ..write('rideLogId: $rideLogId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('memo: $memo')
          ..write(')'))
        .toString();
  }
}

class $RideSegmentCommentsTable extends RideSegmentComments
    with TableInfo<$RideSegmentCommentsTable, RideSegmentCommentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RideSegmentCommentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rideLogIdMeta =
      const VerificationMeta('rideLogId');
  @override
  late final GeneratedColumn<String> rideLogId = GeneratedColumn<String>(
      'ride_log_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES ride_logs (id) ON DELETE CASCADE'));
  static const VerificationMeta _startAtMeta =
      const VerificationMeta('startAt');
  @override
  late final GeneratedColumn<DateTime> startAt = GeneratedColumn<DateTime>(
      'start_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endAtMeta = const VerificationMeta('endAt');
  @override
  late final GeneratedColumn<DateTime> endAt = GeneratedColumn<DateTime>(
      'end_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, rideLogId, startAt, endAt, body, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ride_segment_comments';
  @override
  VerificationContext validateIntegrity(
      Insertable<RideSegmentCommentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ride_log_id')) {
      context.handle(
          _rideLogIdMeta,
          rideLogId.isAcceptableOrUnknown(
              data['ride_log_id']!, _rideLogIdMeta));
    } else if (isInserting) {
      context.missing(_rideLogIdMeta);
    }
    if (data.containsKey('start_at')) {
      context.handle(_startAtMeta,
          startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta));
    } else if (isInserting) {
      context.missing(_startAtMeta);
    }
    if (data.containsKey('end_at')) {
      context.handle(
          _endAtMeta, endAt.isAcceptableOrUnknown(data['end_at']!, _endAtMeta));
    } else if (isInserting) {
      context.missing(_endAtMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RideSegmentCommentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RideSegmentCommentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      rideLogId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ride_log_id'])!,
      startAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_at'])!,
      endAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_at'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $RideSegmentCommentsTable createAlias(String alias) {
    return $RideSegmentCommentsTable(attachedDatabase, alias);
  }
}

class RideSegmentCommentRow extends DataClass
    implements Insertable<RideSegmentCommentRow> {
  final String id;
  final String rideLogId;
  final DateTime startAt;
  final DateTime endAt;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RideSegmentCommentRow(
      {required this.id,
      required this.rideLogId,
      required this.startAt,
      required this.endAt,
      required this.body,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ride_log_id'] = Variable<String>(rideLogId);
    map['start_at'] = Variable<DateTime>(startAt);
    map['end_at'] = Variable<DateTime>(endAt);
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RideSegmentCommentsCompanion toCompanion(bool nullToAbsent) {
    return RideSegmentCommentsCompanion(
      id: Value(id),
      rideLogId: Value(rideLogId),
      startAt: Value(startAt),
      endAt: Value(endAt),
      body: Value(body),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RideSegmentCommentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RideSegmentCommentRow(
      id: serializer.fromJson<String>(json['id']),
      rideLogId: serializer.fromJson<String>(json['rideLogId']),
      startAt: serializer.fromJson<DateTime>(json['startAt']),
      endAt: serializer.fromJson<DateTime>(json['endAt']),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'rideLogId': serializer.toJson<String>(rideLogId),
      'startAt': serializer.toJson<DateTime>(startAt),
      'endAt': serializer.toJson<DateTime>(endAt),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RideSegmentCommentRow copyWith(
          {String? id,
          String? rideLogId,
          DateTime? startAt,
          DateTime? endAt,
          String? body,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      RideSegmentCommentRow(
        id: id ?? this.id,
        rideLogId: rideLogId ?? this.rideLogId,
        startAt: startAt ?? this.startAt,
        endAt: endAt ?? this.endAt,
        body: body ?? this.body,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  RideSegmentCommentRow copyWithCompanion(RideSegmentCommentsCompanion data) {
    return RideSegmentCommentRow(
      id: data.id.present ? data.id.value : this.id,
      rideLogId: data.rideLogId.present ? data.rideLogId.value : this.rideLogId,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      endAt: data.endAt.present ? data.endAt.value : this.endAt,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RideSegmentCommentRow(')
          ..write('id: $id, ')
          ..write('rideLogId: $rideLogId, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, rideLogId, startAt, endAt, body, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RideSegmentCommentRow &&
          other.id == this.id &&
          other.rideLogId == this.rideLogId &&
          other.startAt == this.startAt &&
          other.endAt == this.endAt &&
          other.body == this.body &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RideSegmentCommentsCompanion
    extends UpdateCompanion<RideSegmentCommentRow> {
  final Value<String> id;
  final Value<String> rideLogId;
  final Value<DateTime> startAt;
  final Value<DateTime> endAt;
  final Value<String> body;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RideSegmentCommentsCompanion({
    this.id = const Value.absent(),
    this.rideLogId = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RideSegmentCommentsCompanion.insert({
    required String id,
    required String rideLogId,
    required DateTime startAt,
    required DateTime endAt,
    required String body,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        rideLogId = Value(rideLogId),
        startAt = Value(startAt),
        endAt = Value(endAt),
        body = Value(body),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<RideSegmentCommentRow> custom({
    Expression<String>? id,
    Expression<String>? rideLogId,
    Expression<DateTime>? startAt,
    Expression<DateTime>? endAt,
    Expression<String>? body,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rideLogId != null) 'ride_log_id': rideLogId,
      if (startAt != null) 'start_at': startAt,
      if (endAt != null) 'end_at': endAt,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RideSegmentCommentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? rideLogId,
      Value<DateTime>? startAt,
      Value<DateTime>? endAt,
      Value<String>? body,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return RideSegmentCommentsCompanion(
      id: id ?? this.id,
      rideLogId: rideLogId ?? this.rideLogId,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (rideLogId.present) {
      map['ride_log_id'] = Variable<String>(rideLogId.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<DateTime>(startAt.value);
    }
    if (endAt.present) {
      map['end_at'] = Variable<DateTime>(endAt.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RideSegmentCommentsCompanion(')
          ..write('id: $id, ')
          ..write('rideLogId: $rideLogId, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BikesTable bikes = $BikesTable(this);
  late final $MaintenanceCategoriesTable maintenanceCategories =
      $MaintenanceCategoriesTable(this);
  late final $MaintenanceRecordsTable maintenanceRecords =
      $MaintenanceRecordsTable(this);
  late final $MaintenanceCommentsTable maintenanceComments =
      $MaintenanceCommentsTable(this);
  late final $FuelRecordsTable fuelRecords = $FuelRecordsTable(this);
  late final $MileageOverduesTable mileageOverdues =
      $MileageOverduesTable(this);
  late final $RideLogsTable rideLogs = $RideLogsTable(this);
  late final $RidePointsTable ridePoints = $RidePointsTable(this);
  late final $RideStopsTable rideStops = $RideStopsTable(this);
  late final $RideSegmentCommentsTable rideSegmentComments =
      $RideSegmentCommentsTable(this);
  late final Index ridePointsRideLogId = Index('ride_points_ride_log_id',
      'CREATE INDEX ride_points_ride_log_id ON ride_points (ride_log_id)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        bikes,
        maintenanceCategories,
        maintenanceRecords,
        maintenanceComments,
        fuelRecords,
        mileageOverdues,
        rideLogs,
        ridePoints,
        rideStops,
        rideSegmentComments,
        ridePointsRideLogId
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('bikes',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('maintenance_records', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('maintenance_records',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('maintenance_comments', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('bikes',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('fuel_records', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('bikes',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('mileage_overdues', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('maintenance_categories',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('mileage_overdues', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('bikes',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('ride_logs', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('ride_logs',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('ride_points', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('ride_logs',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('ride_stops', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('ride_logs',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('ride_segment_comments', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$BikesTableCreateCompanionBuilder = BikesCompanion Function({
  required String id,
  required String name,
  Value<String?> manufacturer,
  required String model,
  Value<int?> year,
  Value<int?> displacement,
  Value<DateTime?> purchaseDate,
  Value<int?> purchasePrice,
  Value<String?> licensePlate,
  Value<String?> vin,
  Value<String?> color,
  Value<double> currentMileage,
  Value<String?> imageFileName,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$BikesTableUpdateCompanionBuilder = BikesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> manufacturer,
  Value<String> model,
  Value<int?> year,
  Value<int?> displacement,
  Value<DateTime?> purchaseDate,
  Value<int?> purchasePrice,
  Value<String?> licensePlate,
  Value<String?> vin,
  Value<String?> color,
  Value<double> currentMileage,
  Value<String?> imageFileName,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$BikesTableReferences
    extends BaseReferences<_$AppDatabase, $BikesTable, BikeRow> {
  $$BikesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MaintenanceRecordsTable,
      List<MaintenanceRecordRow>> _maintenanceRecordsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.maintenanceRecords,
          aliasName: 'bikes__id__maintenance_records__bike_id');

  $$MaintenanceRecordsTableProcessedTableManager get maintenanceRecordsRefs {
    final manager =
        $$MaintenanceRecordsTableTableManager($_db, $_db.maintenanceRecords)
            .filter((f) => f.bikeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_maintenanceRecordsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$FuelRecordsTable, List<FuelRecordRow>>
      _fuelRecordsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.fuelRecords,
              aliasName: 'bikes__id__fuel_records__bike_id');

  $$FuelRecordsTableProcessedTableManager get fuelRecordsRefs {
    final manager = $$FuelRecordsTableTableManager($_db, $_db.fuelRecords)
        .filter((f) => f.bikeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fuelRecordsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MileageOverduesTable, List<MileageOverdueRow>>
      _mileageOverduesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.mileageOverdues,
              aliasName: 'bikes__id__mileage_overdues__bike_id');

  $$MileageOverduesTableProcessedTableManager get mileageOverduesRefs {
    final manager =
        $$MileageOverduesTableTableManager($_db, $_db.mileageOverdues)
            .filter((f) => f.bikeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_mileageOverduesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$RideLogsTable, List<RideLogRow>>
      _rideLogsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.rideLogs,
              aliasName: 'bikes__id__ride_logs__bike_id');

  $$RideLogsTableProcessedTableManager get rideLogsRefs {
    final manager = $$RideLogsTableTableManager($_db, $_db.rideLogs)
        .filter((f) => f.bikeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_rideLogsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$BikesTableFilterComposer extends Composer<_$AppDatabase, $BikesTable> {
  $$BikesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get manufacturer => $composableBuilder(
      column: $table.manufacturer, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get model => $composableBuilder(
      column: $table.model, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get displacement => $composableBuilder(
      column: $table.displacement, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get purchasePrice => $composableBuilder(
      column: $table.purchasePrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get licensePlate => $composableBuilder(
      column: $table.licensePlate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vin => $composableBuilder(
      column: $table.vin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get currentMileage => $composableBuilder(
      column: $table.currentMileage,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageFileName => $composableBuilder(
      column: $table.imageFileName, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> maintenanceRecordsRefs(
      Expression<bool> Function($$MaintenanceRecordsTableFilterComposer f) f) {
    final $$MaintenanceRecordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.maintenanceRecords,
        getReferencedColumn: (t) => t.bikeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MaintenanceRecordsTableFilterComposer(
              $db: $db,
              $table: $db.maintenanceRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> fuelRecordsRefs(
      Expression<bool> Function($$FuelRecordsTableFilterComposer f) f) {
    final $$FuelRecordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.fuelRecords,
        getReferencedColumn: (t) => t.bikeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FuelRecordsTableFilterComposer(
              $db: $db,
              $table: $db.fuelRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> mileageOverduesRefs(
      Expression<bool> Function($$MileageOverduesTableFilterComposer f) f) {
    final $$MileageOverduesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.mileageOverdues,
        getReferencedColumn: (t) => t.bikeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MileageOverduesTableFilterComposer(
              $db: $db,
              $table: $db.mileageOverdues,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> rideLogsRefs(
      Expression<bool> Function($$RideLogsTableFilterComposer f) f) {
    final $$RideLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.rideLogs,
        getReferencedColumn: (t) => t.bikeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideLogsTableFilterComposer(
              $db: $db,
              $table: $db.rideLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$BikesTableOrderingComposer
    extends Composer<_$AppDatabase, $BikesTable> {
  $$BikesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get manufacturer => $composableBuilder(
      column: $table.manufacturer,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get model => $composableBuilder(
      column: $table.model, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get displacement => $composableBuilder(
      column: $table.displacement,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get purchasePrice => $composableBuilder(
      column: $table.purchasePrice,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get licensePlate => $composableBuilder(
      column: $table.licensePlate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vin => $composableBuilder(
      column: $table.vin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get currentMileage => $composableBuilder(
      column: $table.currentMileage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageFileName => $composableBuilder(
      column: $table.imageFileName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$BikesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BikesTable> {
  $$BikesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get manufacturer => $composableBuilder(
      column: $table.manufacturer, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get displacement => $composableBuilder(
      column: $table.displacement, builder: (column) => column);

  GeneratedColumn<DateTime> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => column);

  GeneratedColumn<int> get purchasePrice => $composableBuilder(
      column: $table.purchasePrice, builder: (column) => column);

  GeneratedColumn<String> get licensePlate => $composableBuilder(
      column: $table.licensePlate, builder: (column) => column);

  GeneratedColumn<String> get vin =>
      $composableBuilder(column: $table.vin, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<double> get currentMileage => $composableBuilder(
      column: $table.currentMileage, builder: (column) => column);

  GeneratedColumn<String> get imageFileName => $composableBuilder(
      column: $table.imageFileName, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> maintenanceRecordsRefs<T extends Object>(
      Expression<T> Function($$MaintenanceRecordsTableAnnotationComposer a) f) {
    final $$MaintenanceRecordsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.maintenanceRecords,
            getReferencedColumn: (t) => t.bikeId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$MaintenanceRecordsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.maintenanceRecords,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> fuelRecordsRefs<T extends Object>(
      Expression<T> Function($$FuelRecordsTableAnnotationComposer a) f) {
    final $$FuelRecordsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.fuelRecords,
        getReferencedColumn: (t) => t.bikeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FuelRecordsTableAnnotationComposer(
              $db: $db,
              $table: $db.fuelRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> mileageOverduesRefs<T extends Object>(
      Expression<T> Function($$MileageOverduesTableAnnotationComposer a) f) {
    final $$MileageOverduesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.mileageOverdues,
        getReferencedColumn: (t) => t.bikeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MileageOverduesTableAnnotationComposer(
              $db: $db,
              $table: $db.mileageOverdues,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> rideLogsRefs<T extends Object>(
      Expression<T> Function($$RideLogsTableAnnotationComposer a) f) {
    final $$RideLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.rideLogs,
        getReferencedColumn: (t) => t.bikeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.rideLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$BikesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BikesTable,
    BikeRow,
    $$BikesTableFilterComposer,
    $$BikesTableOrderingComposer,
    $$BikesTableAnnotationComposer,
    $$BikesTableCreateCompanionBuilder,
    $$BikesTableUpdateCompanionBuilder,
    (BikeRow, $$BikesTableReferences),
    BikeRow,
    PrefetchHooks Function(
        {bool maintenanceRecordsRefs,
        bool fuelRecordsRefs,
        bool mileageOverduesRefs,
        bool rideLogsRefs})> {
  $$BikesTableTableManager(_$AppDatabase db, $BikesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BikesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BikesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BikesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> manufacturer = const Value.absent(),
            Value<String> model = const Value.absent(),
            Value<int?> year = const Value.absent(),
            Value<int?> displacement = const Value.absent(),
            Value<DateTime?> purchaseDate = const Value.absent(),
            Value<int?> purchasePrice = const Value.absent(),
            Value<String?> licensePlate = const Value.absent(),
            Value<String?> vin = const Value.absent(),
            Value<String?> color = const Value.absent(),
            Value<double> currentMileage = const Value.absent(),
            Value<String?> imageFileName = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BikesCompanion(
            id: id,
            name: name,
            manufacturer: manufacturer,
            model: model,
            year: year,
            displacement: displacement,
            purchaseDate: purchaseDate,
            purchasePrice: purchasePrice,
            licensePlate: licensePlate,
            vin: vin,
            color: color,
            currentMileage: currentMileage,
            imageFileName: imageFileName,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> manufacturer = const Value.absent(),
            required String model,
            Value<int?> year = const Value.absent(),
            Value<int?> displacement = const Value.absent(),
            Value<DateTime?> purchaseDate = const Value.absent(),
            Value<int?> purchasePrice = const Value.absent(),
            Value<String?> licensePlate = const Value.absent(),
            Value<String?> vin = const Value.absent(),
            Value<String?> color = const Value.absent(),
            Value<double> currentMileage = const Value.absent(),
            Value<String?> imageFileName = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BikesCompanion.insert(
            id: id,
            name: name,
            manufacturer: manufacturer,
            model: model,
            year: year,
            displacement: displacement,
            purchaseDate: purchaseDate,
            purchasePrice: purchasePrice,
            licensePlate: licensePlate,
            vin: vin,
            color: color,
            currentMileage: currentMileage,
            imageFileName: imageFileName,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$BikesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {maintenanceRecordsRefs = false,
              fuelRecordsRefs = false,
              mileageOverduesRefs = false,
              rideLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (maintenanceRecordsRefs) db.maintenanceRecords,
                if (fuelRecordsRefs) db.fuelRecords,
                if (mileageOverduesRefs) db.mileageOverdues,
                if (rideLogsRefs) db.rideLogs
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (maintenanceRecordsRefs)
                    await $_getPrefetchedData<BikeRow, $BikesTable,
                            MaintenanceRecordRow>(
                        currentTable: table,
                        referencedTable: $$BikesTableReferences
                            ._maintenanceRecordsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BikesTableReferences(db, table, p0)
                                .maintenanceRecordsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bikeId == item.id),
                        typedResults: items),
                  if (fuelRecordsRefs)
                    await $_getPrefetchedData<BikeRow, $BikesTable,
                            FuelRecordRow>(
                        currentTable: table,
                        referencedTable:
                            $$BikesTableReferences._fuelRecordsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BikesTableReferences(db, table, p0)
                                .fuelRecordsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bikeId == item.id),
                        typedResults: items),
                  if (mileageOverduesRefs)
                    await $_getPrefetchedData<BikeRow, $BikesTable,
                            MileageOverdueRow>(
                        currentTable: table,
                        referencedTable: $$BikesTableReferences
                            ._mileageOverduesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BikesTableReferences(db, table, p0)
                                .mileageOverduesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bikeId == item.id),
                        typedResults: items),
                  if (rideLogsRefs)
                    await $_getPrefetchedData<BikeRow, $BikesTable, RideLogRow>(
                        currentTable: table,
                        referencedTable:
                            $$BikesTableReferences._rideLogsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BikesTableReferences(db, table, p0).rideLogsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bikeId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$BikesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BikesTable,
    BikeRow,
    $$BikesTableFilterComposer,
    $$BikesTableOrderingComposer,
    $$BikesTableAnnotationComposer,
    $$BikesTableCreateCompanionBuilder,
    $$BikesTableUpdateCompanionBuilder,
    (BikeRow, $$BikesTableReferences),
    BikeRow,
    PrefetchHooks Function(
        {bool maintenanceRecordsRefs,
        bool fuelRecordsRefs,
        bool mileageOverduesRefs,
        bool rideLogsRefs})>;
typedef $$MaintenanceCategoriesTableCreateCompanionBuilder
    = MaintenanceCategoriesCompanion Function({
  required String id,
  required String name,
  Value<int?> intervalKm,
  Value<int?> intervalMonths,
  Value<bool> isCustomPart,
  Value<int> sortOrder,
  Value<int> rowid,
});
typedef $$MaintenanceCategoriesTableUpdateCompanionBuilder
    = MaintenanceCategoriesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int?> intervalKm,
  Value<int?> intervalMonths,
  Value<bool> isCustomPart,
  Value<int> sortOrder,
  Value<int> rowid,
});

final class $$MaintenanceCategoriesTableReferences extends BaseReferences<
    _$AppDatabase, $MaintenanceCategoriesTable, MaintenanceCategoryRow> {
  $$MaintenanceCategoriesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MaintenanceRecordsTable,
      List<MaintenanceRecordRow>> _maintenanceRecordsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.maintenanceRecords,
          aliasName:
              'maintenance_categories__id__maintenance_records__category_id');

  $$MaintenanceRecordsTableProcessedTableManager get maintenanceRecordsRefs {
    final manager = $$MaintenanceRecordsTableTableManager(
            $_db, $_db.maintenanceRecords)
        .filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_maintenanceRecordsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MileageOverduesTable, List<MileageOverdueRow>>
      _mileageOverduesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.mileageOverdues,
              aliasName:
                  'maintenance_categories__id__mileage_overdues__category_id');

  $$MileageOverduesTableProcessedTableManager get mileageOverduesRefs {
    final manager = $$MileageOverduesTableTableManager(
            $_db, $_db.mileageOverdues)
        .filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_mileageOverduesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MaintenanceCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $MaintenanceCategoriesTable> {
  $$MaintenanceCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get intervalKm => $composableBuilder(
      column: $table.intervalKm, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get intervalMonths => $composableBuilder(
      column: $table.intervalMonths,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCustomPart => $composableBuilder(
      column: $table.isCustomPart, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  Expression<bool> maintenanceRecordsRefs(
      Expression<bool> Function($$MaintenanceRecordsTableFilterComposer f) f) {
    final $$MaintenanceRecordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.maintenanceRecords,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MaintenanceRecordsTableFilterComposer(
              $db: $db,
              $table: $db.maintenanceRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> mileageOverduesRefs(
      Expression<bool> Function($$MileageOverduesTableFilterComposer f) f) {
    final $$MileageOverduesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.mileageOverdues,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MileageOverduesTableFilterComposer(
              $db: $db,
              $table: $db.mileageOverdues,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MaintenanceCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MaintenanceCategoriesTable> {
  $$MaintenanceCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get intervalKm => $composableBuilder(
      column: $table.intervalKm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get intervalMonths => $composableBuilder(
      column: $table.intervalMonths,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCustomPart => $composableBuilder(
      column: $table.isCustomPart,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$MaintenanceCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaintenanceCategoriesTable> {
  $$MaintenanceCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get intervalKm => $composableBuilder(
      column: $table.intervalKm, builder: (column) => column);

  GeneratedColumn<int> get intervalMonths => $composableBuilder(
      column: $table.intervalMonths, builder: (column) => column);

  GeneratedColumn<bool> get isCustomPart => $composableBuilder(
      column: $table.isCustomPart, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> maintenanceRecordsRefs<T extends Object>(
      Expression<T> Function($$MaintenanceRecordsTableAnnotationComposer a) f) {
    final $$MaintenanceRecordsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.maintenanceRecords,
            getReferencedColumn: (t) => t.categoryId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$MaintenanceRecordsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.maintenanceRecords,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> mileageOverduesRefs<T extends Object>(
      Expression<T> Function($$MileageOverduesTableAnnotationComposer a) f) {
    final $$MileageOverduesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.mileageOverdues,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MileageOverduesTableAnnotationComposer(
              $db: $db,
              $table: $db.mileageOverdues,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MaintenanceCategoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MaintenanceCategoriesTable,
    MaintenanceCategoryRow,
    $$MaintenanceCategoriesTableFilterComposer,
    $$MaintenanceCategoriesTableOrderingComposer,
    $$MaintenanceCategoriesTableAnnotationComposer,
    $$MaintenanceCategoriesTableCreateCompanionBuilder,
    $$MaintenanceCategoriesTableUpdateCompanionBuilder,
    (MaintenanceCategoryRow, $$MaintenanceCategoriesTableReferences),
    MaintenanceCategoryRow,
    PrefetchHooks Function(
        {bool maintenanceRecordsRefs, bool mileageOverduesRefs})> {
  $$MaintenanceCategoriesTableTableManager(
      _$AppDatabase db, $MaintenanceCategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceCategoriesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenanceCategoriesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaintenanceCategoriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int?> intervalKm = const Value.absent(),
            Value<int?> intervalMonths = const Value.absent(),
            Value<bool> isCustomPart = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MaintenanceCategoriesCompanion(
            id: id,
            name: name,
            intervalKm: intervalKm,
            intervalMonths: intervalMonths,
            isCustomPart: isCustomPart,
            sortOrder: sortOrder,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<int?> intervalKm = const Value.absent(),
            Value<int?> intervalMonths = const Value.absent(),
            Value<bool> isCustomPart = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MaintenanceCategoriesCompanion.insert(
            id: id,
            name: name,
            intervalKm: intervalKm,
            intervalMonths: intervalMonths,
            isCustomPart: isCustomPart,
            sortOrder: sortOrder,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MaintenanceCategoriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {maintenanceRecordsRefs = false, mileageOverduesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (maintenanceRecordsRefs) db.maintenanceRecords,
                if (mileageOverduesRefs) db.mileageOverdues
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (maintenanceRecordsRefs)
                    await $_getPrefetchedData<MaintenanceCategoryRow,
                            $MaintenanceCategoriesTable, MaintenanceRecordRow>(
                        currentTable: table,
                        referencedTable: $$MaintenanceCategoriesTableReferences
                            ._maintenanceRecordsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MaintenanceCategoriesTableReferences(
                                    db, table, p0)
                                .maintenanceRecordsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.id),
                        typedResults: items),
                  if (mileageOverduesRefs)
                    await $_getPrefetchedData<MaintenanceCategoryRow,
                            $MaintenanceCategoriesTable, MileageOverdueRow>(
                        currentTable: table,
                        referencedTable: $$MaintenanceCategoriesTableReferences
                            ._mileageOverduesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MaintenanceCategoriesTableReferences(
                                    db, table, p0)
                                .mileageOverduesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$MaintenanceCategoriesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $MaintenanceCategoriesTable,
        MaintenanceCategoryRow,
        $$MaintenanceCategoriesTableFilterComposer,
        $$MaintenanceCategoriesTableOrderingComposer,
        $$MaintenanceCategoriesTableAnnotationComposer,
        $$MaintenanceCategoriesTableCreateCompanionBuilder,
        $$MaintenanceCategoriesTableUpdateCompanionBuilder,
        (MaintenanceCategoryRow, $$MaintenanceCategoriesTableReferences),
        MaintenanceCategoryRow,
        PrefetchHooks Function(
            {bool maintenanceRecordsRefs, bool mileageOverduesRefs})>;
typedef $$MaintenanceRecordsTableCreateCompanionBuilder
    = MaintenanceRecordsCompanion Function({
  required String id,
  required String bikeId,
  required String categoryId,
  required DateTime date,
  Value<double?> mileage,
  required WorkType workType,
  Value<String?> shopName,
  Value<int?> cost,
  Value<String?> partName,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$MaintenanceRecordsTableUpdateCompanionBuilder
    = MaintenanceRecordsCompanion Function({
  Value<String> id,
  Value<String> bikeId,
  Value<String> categoryId,
  Value<DateTime> date,
  Value<double?> mileage,
  Value<WorkType> workType,
  Value<String?> shopName,
  Value<int?> cost,
  Value<String?> partName,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$MaintenanceRecordsTableReferences extends BaseReferences<
    _$AppDatabase, $MaintenanceRecordsTable, MaintenanceRecordRow> {
  $$MaintenanceRecordsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $BikesTable _bikeIdTable(_$AppDatabase db) =>
      db.bikes.createAlias('maintenance_records__bike_id__bikes__id');

  $$BikesTableProcessedTableManager get bikeId {
    final $_column = $_itemColumn<String>('bike_id')!;

    final manager = $$BikesTableTableManager($_db, $_db.bikes)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bikeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $MaintenanceCategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.maintenanceCategories.createAlias(
          'maintenance_records__category_id__maintenance_categories__id');

  $$MaintenanceCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$MaintenanceCategoriesTableTableManager(
            $_db, $_db.maintenanceCategories)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$MaintenanceCommentsTable,
      List<MaintenanceCommentRow>> _maintenanceCommentsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.maintenanceComments,
          aliasName:
              'maintenance_records__id__maintenance_comments__record_id');

  $$MaintenanceCommentsTableProcessedTableManager get maintenanceCommentsRefs {
    final manager = $$MaintenanceCommentsTableTableManager(
            $_db, $_db.maintenanceComments)
        .filter((f) => f.recordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_maintenanceCommentsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MaintenanceRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $MaintenanceRecordsTable> {
  $$MaintenanceRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get mileage => $composableBuilder(
      column: $table.mileage, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<WorkType, WorkType, String> get workType =>
      $composableBuilder(
          column: $table.workType,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get shopName => $composableBuilder(
      column: $table.shopName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cost => $composableBuilder(
      column: $table.cost, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get partName => $composableBuilder(
      column: $table.partName, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$BikesTableFilterComposer get bikeId {
    final $$BikesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableFilterComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MaintenanceCategoriesTableFilterComposer get categoryId {
    final $$MaintenanceCategoriesTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryId,
            referencedTable: $db.maintenanceCategories,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$MaintenanceCategoriesTableFilterComposer(
                  $db: $db,
                  $table: $db.maintenanceCategories,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  Expression<bool> maintenanceCommentsRefs(
      Expression<bool> Function($$MaintenanceCommentsTableFilterComposer f) f) {
    final $$MaintenanceCommentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.maintenanceComments,
        getReferencedColumn: (t) => t.recordId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MaintenanceCommentsTableFilterComposer(
              $db: $db,
              $table: $db.maintenanceComments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MaintenanceRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $MaintenanceRecordsTable> {
  $$MaintenanceRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get mileage => $composableBuilder(
      column: $table.mileage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get workType => $composableBuilder(
      column: $table.workType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get shopName => $composableBuilder(
      column: $table.shopName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cost => $composableBuilder(
      column: $table.cost, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get partName => $composableBuilder(
      column: $table.partName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$BikesTableOrderingComposer get bikeId {
    final $$BikesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableOrderingComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MaintenanceCategoriesTableOrderingComposer get categoryId {
    final $$MaintenanceCategoriesTableOrderingComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryId,
            referencedTable: $db.maintenanceCategories,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$MaintenanceCategoriesTableOrderingComposer(
                  $db: $db,
                  $table: $db.maintenanceCategories,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$MaintenanceRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaintenanceRecordsTable> {
  $$MaintenanceRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get mileage =>
      $composableBuilder(column: $table.mileage, builder: (column) => column);

  GeneratedColumnWithTypeConverter<WorkType, String> get workType =>
      $composableBuilder(column: $table.workType, builder: (column) => column);

  GeneratedColumn<String> get shopName =>
      $composableBuilder(column: $table.shopName, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<String> get partName =>
      $composableBuilder(column: $table.partName, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BikesTableAnnotationComposer get bikeId {
    final $$BikesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableAnnotationComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MaintenanceCategoriesTableAnnotationComposer get categoryId {
    final $$MaintenanceCategoriesTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryId,
            referencedTable: $db.maintenanceCategories,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$MaintenanceCategoriesTableAnnotationComposer(
                  $db: $db,
                  $table: $db.maintenanceCategories,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  Expression<T> maintenanceCommentsRefs<T extends Object>(
      Expression<T> Function($$MaintenanceCommentsTableAnnotationComposer a)
          f) {
    final $$MaintenanceCommentsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.maintenanceComments,
            getReferencedColumn: (t) => t.recordId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$MaintenanceCommentsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.maintenanceComments,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$MaintenanceRecordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MaintenanceRecordsTable,
    MaintenanceRecordRow,
    $$MaintenanceRecordsTableFilterComposer,
    $$MaintenanceRecordsTableOrderingComposer,
    $$MaintenanceRecordsTableAnnotationComposer,
    $$MaintenanceRecordsTableCreateCompanionBuilder,
    $$MaintenanceRecordsTableUpdateCompanionBuilder,
    (MaintenanceRecordRow, $$MaintenanceRecordsTableReferences),
    MaintenanceRecordRow,
    PrefetchHooks Function(
        {bool bikeId, bool categoryId, bool maintenanceCommentsRefs})> {
  $$MaintenanceRecordsTableTableManager(
      _$AppDatabase db, $MaintenanceRecordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenanceRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaintenanceRecordsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> bikeId = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<double?> mileage = const Value.absent(),
            Value<WorkType> workType = const Value.absent(),
            Value<String?> shopName = const Value.absent(),
            Value<int?> cost = const Value.absent(),
            Value<String?> partName = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MaintenanceRecordsCompanion(
            id: id,
            bikeId: bikeId,
            categoryId: categoryId,
            date: date,
            mileage: mileage,
            workType: workType,
            shopName: shopName,
            cost: cost,
            partName: partName,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String bikeId,
            required String categoryId,
            required DateTime date,
            Value<double?> mileage = const Value.absent(),
            required WorkType workType,
            Value<String?> shopName = const Value.absent(),
            Value<int?> cost = const Value.absent(),
            Value<String?> partName = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              MaintenanceRecordsCompanion.insert(
            id: id,
            bikeId: bikeId,
            categoryId: categoryId,
            date: date,
            mileage: mileage,
            workType: workType,
            shopName: shopName,
            cost: cost,
            partName: partName,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MaintenanceRecordsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {bikeId = false,
              categoryId = false,
              maintenanceCommentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (maintenanceCommentsRefs) db.maintenanceComments
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bikeId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bikeId,
                    referencedTable:
                        $$MaintenanceRecordsTableReferences._bikeIdTable(db),
                    referencedColumn:
                        $$MaintenanceRecordsTableReferences._bikeIdTable(db).id,
                  ) as T;
                }
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable: $$MaintenanceRecordsTableReferences
                        ._categoryIdTable(db),
                    referencedColumn: $$MaintenanceRecordsTableReferences
                        ._categoryIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (maintenanceCommentsRefs)
                    await $_getPrefetchedData<MaintenanceRecordRow,
                            $MaintenanceRecordsTable, MaintenanceCommentRow>(
                        currentTable: table,
                        referencedTable: $$MaintenanceRecordsTableReferences
                            ._maintenanceCommentsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MaintenanceRecordsTableReferences(db, table, p0)
                                .maintenanceCommentsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.recordId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$MaintenanceRecordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MaintenanceRecordsTable,
    MaintenanceRecordRow,
    $$MaintenanceRecordsTableFilterComposer,
    $$MaintenanceRecordsTableOrderingComposer,
    $$MaintenanceRecordsTableAnnotationComposer,
    $$MaintenanceRecordsTableCreateCompanionBuilder,
    $$MaintenanceRecordsTableUpdateCompanionBuilder,
    (MaintenanceRecordRow, $$MaintenanceRecordsTableReferences),
    MaintenanceRecordRow,
    PrefetchHooks Function(
        {bool bikeId, bool categoryId, bool maintenanceCommentsRefs})>;
typedef $$MaintenanceCommentsTableCreateCompanionBuilder
    = MaintenanceCommentsCompanion Function({
  required String recordId,
  required String body,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$MaintenanceCommentsTableUpdateCompanionBuilder
    = MaintenanceCommentsCompanion Function({
  Value<String> recordId,
  Value<String> body,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$MaintenanceCommentsTableReferences extends BaseReferences<
    _$AppDatabase, $MaintenanceCommentsTable, MaintenanceCommentRow> {
  $$MaintenanceCommentsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $MaintenanceRecordsTable _recordIdTable(_$AppDatabase db) => db
      .maintenanceRecords
      .createAlias('maintenance_comments__record_id__maintenance_records__id');

  $$MaintenanceRecordsTableProcessedTableManager get recordId {
    final $_column = $_itemColumn<String>('record_id')!;

    final manager =
        $$MaintenanceRecordsTableTableManager($_db, $_db.maintenanceRecords)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MaintenanceCommentsTableFilterComposer
    extends Composer<_$AppDatabase, $MaintenanceCommentsTable> {
  $$MaintenanceCommentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$MaintenanceRecordsTableFilterComposer get recordId {
    final $$MaintenanceRecordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recordId,
        referencedTable: $db.maintenanceRecords,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MaintenanceRecordsTableFilterComposer(
              $db: $db,
              $table: $db.maintenanceRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MaintenanceCommentsTableOrderingComposer
    extends Composer<_$AppDatabase, $MaintenanceCommentsTable> {
  $$MaintenanceCommentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$MaintenanceRecordsTableOrderingComposer get recordId {
    final $$MaintenanceRecordsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recordId,
        referencedTable: $db.maintenanceRecords,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MaintenanceRecordsTableOrderingComposer(
              $db: $db,
              $table: $db.maintenanceRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MaintenanceCommentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaintenanceCommentsTable> {
  $$MaintenanceCommentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MaintenanceRecordsTableAnnotationComposer get recordId {
    final $$MaintenanceRecordsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.recordId,
            referencedTable: $db.maintenanceRecords,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$MaintenanceRecordsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.maintenanceRecords,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$MaintenanceCommentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MaintenanceCommentsTable,
    MaintenanceCommentRow,
    $$MaintenanceCommentsTableFilterComposer,
    $$MaintenanceCommentsTableOrderingComposer,
    $$MaintenanceCommentsTableAnnotationComposer,
    $$MaintenanceCommentsTableCreateCompanionBuilder,
    $$MaintenanceCommentsTableUpdateCompanionBuilder,
    (MaintenanceCommentRow, $$MaintenanceCommentsTableReferences),
    MaintenanceCommentRow,
    PrefetchHooks Function({bool recordId})> {
  $$MaintenanceCommentsTableTableManager(
      _$AppDatabase db, $MaintenanceCommentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceCommentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenanceCommentsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaintenanceCommentsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> recordId = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MaintenanceCommentsCompanion(
            recordId: recordId,
            body: body,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String recordId,
            required String body,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              MaintenanceCommentsCompanion.insert(
            recordId: recordId,
            body: body,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MaintenanceCommentsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({recordId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (recordId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.recordId,
                    referencedTable:
                        $$MaintenanceCommentsTableReferences._recordIdTable(db),
                    referencedColumn: $$MaintenanceCommentsTableReferences
                        ._recordIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$MaintenanceCommentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MaintenanceCommentsTable,
    MaintenanceCommentRow,
    $$MaintenanceCommentsTableFilterComposer,
    $$MaintenanceCommentsTableOrderingComposer,
    $$MaintenanceCommentsTableAnnotationComposer,
    $$MaintenanceCommentsTableCreateCompanionBuilder,
    $$MaintenanceCommentsTableUpdateCompanionBuilder,
    (MaintenanceCommentRow, $$MaintenanceCommentsTableReferences),
    MaintenanceCommentRow,
    PrefetchHooks Function({bool recordId})>;
typedef $$FuelRecordsTableCreateCompanionBuilder = FuelRecordsCompanion
    Function({
  required String id,
  required String bikeId,
  required DateTime date,
  Value<int?> minuteOfDay,
  required double mileage,
  Value<double?> tripDistance,
  Value<bool> isMileageEstimated,
  required double liters,
  Value<int?> cost,
  Value<bool> isFullTank,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$FuelRecordsTableUpdateCompanionBuilder = FuelRecordsCompanion
    Function({
  Value<String> id,
  Value<String> bikeId,
  Value<DateTime> date,
  Value<int?> minuteOfDay,
  Value<double> mileage,
  Value<double?> tripDistance,
  Value<bool> isMileageEstimated,
  Value<double> liters,
  Value<int?> cost,
  Value<bool> isFullTank,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$FuelRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $FuelRecordsTable, FuelRecordRow> {
  $$FuelRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BikesTable _bikeIdTable(_$AppDatabase db) =>
      db.bikes.createAlias('fuel_records__bike_id__bikes__id');

  $$BikesTableProcessedTableManager get bikeId {
    final $_column = $_itemColumn<String>('bike_id')!;

    final manager = $$BikesTableTableManager($_db, $_db.bikes)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bikeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$FuelRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $FuelRecordsTable> {
  $$FuelRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
      column: $table.minuteOfDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get mileage => $composableBuilder(
      column: $table.mileage, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get tripDistance => $composableBuilder(
      column: $table.tripDistance, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isMileageEstimated => $composableBuilder(
      column: $table.isMileageEstimated,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get liters => $composableBuilder(
      column: $table.liters, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cost => $composableBuilder(
      column: $table.cost, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFullTank => $composableBuilder(
      column: $table.isFullTank, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$BikesTableFilterComposer get bikeId {
    final $$BikesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableFilterComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FuelRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $FuelRecordsTable> {
  $$FuelRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
      column: $table.minuteOfDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get mileage => $composableBuilder(
      column: $table.mileage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get tripDistance => $composableBuilder(
      column: $table.tripDistance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isMileageEstimated => $composableBuilder(
      column: $table.isMileageEstimated,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get liters => $composableBuilder(
      column: $table.liters, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cost => $composableBuilder(
      column: $table.cost, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFullTank => $composableBuilder(
      column: $table.isFullTank, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$BikesTableOrderingComposer get bikeId {
    final $$BikesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableOrderingComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FuelRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FuelRecordsTable> {
  $$FuelRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
      column: $table.minuteOfDay, builder: (column) => column);

  GeneratedColumn<double> get mileage =>
      $composableBuilder(column: $table.mileage, builder: (column) => column);

  GeneratedColumn<double> get tripDistance => $composableBuilder(
      column: $table.tripDistance, builder: (column) => column);

  GeneratedColumn<bool> get isMileageEstimated => $composableBuilder(
      column: $table.isMileageEstimated, builder: (column) => column);

  GeneratedColumn<double> get liters =>
      $composableBuilder(column: $table.liters, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<bool> get isFullTank => $composableBuilder(
      column: $table.isFullTank, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BikesTableAnnotationComposer get bikeId {
    final $$BikesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableAnnotationComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FuelRecordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FuelRecordsTable,
    FuelRecordRow,
    $$FuelRecordsTableFilterComposer,
    $$FuelRecordsTableOrderingComposer,
    $$FuelRecordsTableAnnotationComposer,
    $$FuelRecordsTableCreateCompanionBuilder,
    $$FuelRecordsTableUpdateCompanionBuilder,
    (FuelRecordRow, $$FuelRecordsTableReferences),
    FuelRecordRow,
    PrefetchHooks Function({bool bikeId})> {
  $$FuelRecordsTableTableManager(_$AppDatabase db, $FuelRecordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FuelRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FuelRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FuelRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> bikeId = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<int?> minuteOfDay = const Value.absent(),
            Value<double> mileage = const Value.absent(),
            Value<double?> tripDistance = const Value.absent(),
            Value<bool> isMileageEstimated = const Value.absent(),
            Value<double> liters = const Value.absent(),
            Value<int?> cost = const Value.absent(),
            Value<bool> isFullTank = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FuelRecordsCompanion(
            id: id,
            bikeId: bikeId,
            date: date,
            minuteOfDay: minuteOfDay,
            mileage: mileage,
            tripDistance: tripDistance,
            isMileageEstimated: isMileageEstimated,
            liters: liters,
            cost: cost,
            isFullTank: isFullTank,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String bikeId,
            required DateTime date,
            Value<int?> minuteOfDay = const Value.absent(),
            required double mileage,
            Value<double?> tripDistance = const Value.absent(),
            Value<bool> isMileageEstimated = const Value.absent(),
            required double liters,
            Value<int?> cost = const Value.absent(),
            Value<bool> isFullTank = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              FuelRecordsCompanion.insert(
            id: id,
            bikeId: bikeId,
            date: date,
            minuteOfDay: minuteOfDay,
            mileage: mileage,
            tripDistance: tripDistance,
            isMileageEstimated: isMileageEstimated,
            liters: liters,
            cost: cost,
            isFullTank: isFullTank,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$FuelRecordsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bikeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bikeId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bikeId,
                    referencedTable:
                        $$FuelRecordsTableReferences._bikeIdTable(db),
                    referencedColumn:
                        $$FuelRecordsTableReferences._bikeIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$FuelRecordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FuelRecordsTable,
    FuelRecordRow,
    $$FuelRecordsTableFilterComposer,
    $$FuelRecordsTableOrderingComposer,
    $$FuelRecordsTableAnnotationComposer,
    $$FuelRecordsTableCreateCompanionBuilder,
    $$FuelRecordsTableUpdateCompanionBuilder,
    (FuelRecordRow, $$FuelRecordsTableReferences),
    FuelRecordRow,
    PrefetchHooks Function({bool bikeId})>;
typedef $$MileageOverduesTableCreateCompanionBuilder = MileageOverduesCompanion
    Function({
  required String bikeId,
  required String categoryId,
  required DateTime since,
  Value<bool> acknowledged,
  Value<int> rowid,
});
typedef $$MileageOverduesTableUpdateCompanionBuilder = MileageOverduesCompanion
    Function({
  Value<String> bikeId,
  Value<String> categoryId,
  Value<DateTime> since,
  Value<bool> acknowledged,
  Value<int> rowid,
});

final class $$MileageOverduesTableReferences extends BaseReferences<
    _$AppDatabase, $MileageOverduesTable, MileageOverdueRow> {
  $$MileageOverduesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $BikesTable _bikeIdTable(_$AppDatabase db) =>
      db.bikes.createAlias('mileage_overdues__bike_id__bikes__id');

  $$BikesTableProcessedTableManager get bikeId {
    final $_column = $_itemColumn<String>('bike_id')!;

    final manager = $$BikesTableTableManager($_db, $_db.bikes)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bikeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $MaintenanceCategoriesTable _categoryIdTable(_$AppDatabase db) => db
      .maintenanceCategories
      .createAlias('mileage_overdues__category_id__maintenance_categories__id');

  $$MaintenanceCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$MaintenanceCategoriesTableTableManager(
            $_db, $_db.maintenanceCategories)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MileageOverduesTableFilterComposer
    extends Composer<_$AppDatabase, $MileageOverduesTable> {
  $$MileageOverduesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get since => $composableBuilder(
      column: $table.since, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get acknowledged => $composableBuilder(
      column: $table.acknowledged, builder: (column) => ColumnFilters(column));

  $$BikesTableFilterComposer get bikeId {
    final $$BikesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableFilterComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MaintenanceCategoriesTableFilterComposer get categoryId {
    final $$MaintenanceCategoriesTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryId,
            referencedTable: $db.maintenanceCategories,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$MaintenanceCategoriesTableFilterComposer(
                  $db: $db,
                  $table: $db.maintenanceCategories,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$MileageOverduesTableOrderingComposer
    extends Composer<_$AppDatabase, $MileageOverduesTable> {
  $$MileageOverduesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get since => $composableBuilder(
      column: $table.since, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get acknowledged => $composableBuilder(
      column: $table.acknowledged,
      builder: (column) => ColumnOrderings(column));

  $$BikesTableOrderingComposer get bikeId {
    final $$BikesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableOrderingComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MaintenanceCategoriesTableOrderingComposer get categoryId {
    final $$MaintenanceCategoriesTableOrderingComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryId,
            referencedTable: $db.maintenanceCategories,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$MaintenanceCategoriesTableOrderingComposer(
                  $db: $db,
                  $table: $db.maintenanceCategories,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$MileageOverduesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MileageOverduesTable> {
  $$MileageOverduesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get since =>
      $composableBuilder(column: $table.since, builder: (column) => column);

  GeneratedColumn<bool> get acknowledged => $composableBuilder(
      column: $table.acknowledged, builder: (column) => column);

  $$BikesTableAnnotationComposer get bikeId {
    final $$BikesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableAnnotationComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MaintenanceCategoriesTableAnnotationComposer get categoryId {
    final $$MaintenanceCategoriesTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryId,
            referencedTable: $db.maintenanceCategories,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$MaintenanceCategoriesTableAnnotationComposer(
                  $db: $db,
                  $table: $db.maintenanceCategories,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$MileageOverduesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MileageOverduesTable,
    MileageOverdueRow,
    $$MileageOverduesTableFilterComposer,
    $$MileageOverduesTableOrderingComposer,
    $$MileageOverduesTableAnnotationComposer,
    $$MileageOverduesTableCreateCompanionBuilder,
    $$MileageOverduesTableUpdateCompanionBuilder,
    (MileageOverdueRow, $$MileageOverduesTableReferences),
    MileageOverdueRow,
    PrefetchHooks Function({bool bikeId, bool categoryId})> {
  $$MileageOverduesTableTableManager(
      _$AppDatabase db, $MileageOverduesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MileageOverduesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MileageOverduesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MileageOverduesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> bikeId = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<DateTime> since = const Value.absent(),
            Value<bool> acknowledged = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MileageOverduesCompanion(
            bikeId: bikeId,
            categoryId: categoryId,
            since: since,
            acknowledged: acknowledged,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String bikeId,
            required String categoryId,
            required DateTime since,
            Value<bool> acknowledged = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MileageOverduesCompanion.insert(
            bikeId: bikeId,
            categoryId: categoryId,
            since: since,
            acknowledged: acknowledged,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MileageOverduesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bikeId = false, categoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bikeId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bikeId,
                    referencedTable:
                        $$MileageOverduesTableReferences._bikeIdTable(db),
                    referencedColumn:
                        $$MileageOverduesTableReferences._bikeIdTable(db).id,
                  ) as T;
                }
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable:
                        $$MileageOverduesTableReferences._categoryIdTable(db),
                    referencedColumn: $$MileageOverduesTableReferences
                        ._categoryIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$MileageOverduesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MileageOverduesTable,
    MileageOverdueRow,
    $$MileageOverduesTableFilterComposer,
    $$MileageOverduesTableOrderingComposer,
    $$MileageOverduesTableAnnotationComposer,
    $$MileageOverduesTableCreateCompanionBuilder,
    $$MileageOverduesTableUpdateCompanionBuilder,
    (MileageOverdueRow, $$MileageOverduesTableReferences),
    MileageOverdueRow,
    PrefetchHooks Function({bool bikeId, bool categoryId})>;
typedef $$RideLogsTableCreateCompanionBuilder = RideLogsCompanion Function({
  required String id,
  required String bikeId,
  required RideStatus status,
  required DateTime startedAt,
  Value<DateTime?> departedAt,
  Value<DateTime?> endedAt,
  Value<double> distanceMeters,
  Value<double?> addedKm,
  Value<double?> mileageAtEnd,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$RideLogsTableUpdateCompanionBuilder = RideLogsCompanion Function({
  Value<String> id,
  Value<String> bikeId,
  Value<RideStatus> status,
  Value<DateTime> startedAt,
  Value<DateTime?> departedAt,
  Value<DateTime?> endedAt,
  Value<double> distanceMeters,
  Value<double?> addedKm,
  Value<double?> mileageAtEnd,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$RideLogsTableReferences
    extends BaseReferences<_$AppDatabase, $RideLogsTable, RideLogRow> {
  $$RideLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BikesTable _bikeIdTable(_$AppDatabase db) =>
      db.bikes.createAlias('ride_logs__bike_id__bikes__id');

  $$BikesTableProcessedTableManager get bikeId {
    final $_column = $_itemColumn<String>('bike_id')!;

    final manager = $$BikesTableTableManager($_db, $_db.bikes)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bikeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$RidePointsTable, List<RidePointRow>>
      _ridePointsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.ridePoints,
              aliasName: 'ride_logs__id__ride_points__ride_log_id');

  $$RidePointsTableProcessedTableManager get ridePointsRefs {
    final manager = $$RidePointsTableTableManager($_db, $_db.ridePoints)
        .filter((f) => f.rideLogId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ridePointsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$RideStopsTable, List<RideStopRow>>
      _rideStopsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.rideStops,
              aliasName: 'ride_logs__id__ride_stops__ride_log_id');

  $$RideStopsTableProcessedTableManager get rideStopsRefs {
    final manager = $$RideStopsTableTableManager($_db, $_db.rideStops)
        .filter((f) => f.rideLogId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_rideStopsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$RideSegmentCommentsTable,
      List<RideSegmentCommentRow>> _rideSegmentCommentsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.rideSegmentComments,
          aliasName: 'ride_logs__id__ride_segment_comments__ride_log_id');

  $$RideSegmentCommentsTableProcessedTableManager get rideSegmentCommentsRefs {
    final manager = $$RideSegmentCommentsTableTableManager(
            $_db, $_db.rideSegmentComments)
        .filter((f) => f.rideLogId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_rideSegmentCommentsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$RideLogsTableFilterComposer
    extends Composer<_$AppDatabase, $RideLogsTable> {
  $$RideLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<RideStatus, RideStatus, String> get status =>
      $composableBuilder(
          column: $table.status,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get departedAt => $composableBuilder(
      column: $table.departedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
      column: $table.endedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get distanceMeters => $composableBuilder(
      column: $table.distanceMeters,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get addedKm => $composableBuilder(
      column: $table.addedKm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get mileageAtEnd => $composableBuilder(
      column: $table.mileageAtEnd, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$BikesTableFilterComposer get bikeId {
    final $$BikesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableFilterComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> ridePointsRefs(
      Expression<bool> Function($$RidePointsTableFilterComposer f) f) {
    final $$RidePointsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.ridePoints,
        getReferencedColumn: (t) => t.rideLogId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RidePointsTableFilterComposer(
              $db: $db,
              $table: $db.ridePoints,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> rideStopsRefs(
      Expression<bool> Function($$RideStopsTableFilterComposer f) f) {
    final $$RideStopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.rideStops,
        getReferencedColumn: (t) => t.rideLogId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideStopsTableFilterComposer(
              $db: $db,
              $table: $db.rideStops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> rideSegmentCommentsRefs(
      Expression<bool> Function($$RideSegmentCommentsTableFilterComposer f) f) {
    final $$RideSegmentCommentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.rideSegmentComments,
        getReferencedColumn: (t) => t.rideLogId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideSegmentCommentsTableFilterComposer(
              $db: $db,
              $table: $db.rideSegmentComments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$RideLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $RideLogsTable> {
  $$RideLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get departedAt => $composableBuilder(
      column: $table.departedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
      column: $table.endedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get distanceMeters => $composableBuilder(
      column: $table.distanceMeters,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get addedKm => $composableBuilder(
      column: $table.addedKm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get mileageAtEnd => $composableBuilder(
      column: $table.mileageAtEnd,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$BikesTableOrderingComposer get bikeId {
    final $$BikesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableOrderingComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RideLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RideLogsTable> {
  $$RideLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RideStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get departedAt => $composableBuilder(
      column: $table.departedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<double> get distanceMeters => $composableBuilder(
      column: $table.distanceMeters, builder: (column) => column);

  GeneratedColumn<double> get addedKm =>
      $composableBuilder(column: $table.addedKm, builder: (column) => column);

  GeneratedColumn<double> get mileageAtEnd => $composableBuilder(
      column: $table.mileageAtEnd, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BikesTableAnnotationComposer get bikeId {
    final $$BikesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bikeId,
        referencedTable: $db.bikes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BikesTableAnnotationComposer(
              $db: $db,
              $table: $db.bikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> ridePointsRefs<T extends Object>(
      Expression<T> Function($$RidePointsTableAnnotationComposer a) f) {
    final $$RidePointsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.ridePoints,
        getReferencedColumn: (t) => t.rideLogId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RidePointsTableAnnotationComposer(
              $db: $db,
              $table: $db.ridePoints,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> rideStopsRefs<T extends Object>(
      Expression<T> Function($$RideStopsTableAnnotationComposer a) f) {
    final $$RideStopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.rideStops,
        getReferencedColumn: (t) => t.rideLogId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideStopsTableAnnotationComposer(
              $db: $db,
              $table: $db.rideStops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> rideSegmentCommentsRefs<T extends Object>(
      Expression<T> Function($$RideSegmentCommentsTableAnnotationComposer a)
          f) {
    final $$RideSegmentCommentsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.rideSegmentComments,
            getReferencedColumn: (t) => t.rideLogId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RideSegmentCommentsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.rideSegmentComments,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$RideLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RideLogsTable,
    RideLogRow,
    $$RideLogsTableFilterComposer,
    $$RideLogsTableOrderingComposer,
    $$RideLogsTableAnnotationComposer,
    $$RideLogsTableCreateCompanionBuilder,
    $$RideLogsTableUpdateCompanionBuilder,
    (RideLogRow, $$RideLogsTableReferences),
    RideLogRow,
    PrefetchHooks Function(
        {bool bikeId,
        bool ridePointsRefs,
        bool rideStopsRefs,
        bool rideSegmentCommentsRefs})> {
  $$RideLogsTableTableManager(_$AppDatabase db, $RideLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RideLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RideLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RideLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> bikeId = const Value.absent(),
            Value<RideStatus> status = const Value.absent(),
            Value<DateTime> startedAt = const Value.absent(),
            Value<DateTime?> departedAt = const Value.absent(),
            Value<DateTime?> endedAt = const Value.absent(),
            Value<double> distanceMeters = const Value.absent(),
            Value<double?> addedKm = const Value.absent(),
            Value<double?> mileageAtEnd = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RideLogsCompanion(
            id: id,
            bikeId: bikeId,
            status: status,
            startedAt: startedAt,
            departedAt: departedAt,
            endedAt: endedAt,
            distanceMeters: distanceMeters,
            addedKm: addedKm,
            mileageAtEnd: mileageAtEnd,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String bikeId,
            required RideStatus status,
            required DateTime startedAt,
            Value<DateTime?> departedAt = const Value.absent(),
            Value<DateTime?> endedAt = const Value.absent(),
            Value<double> distanceMeters = const Value.absent(),
            Value<double?> addedKm = const Value.absent(),
            Value<double?> mileageAtEnd = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              RideLogsCompanion.insert(
            id: id,
            bikeId: bikeId,
            status: status,
            startedAt: startedAt,
            departedAt: departedAt,
            endedAt: endedAt,
            distanceMeters: distanceMeters,
            addedKm: addedKm,
            mileageAtEnd: mileageAtEnd,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$RideLogsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {bikeId = false,
              ridePointsRefs = false,
              rideStopsRefs = false,
              rideSegmentCommentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (ridePointsRefs) db.ridePoints,
                if (rideStopsRefs) db.rideStops,
                if (rideSegmentCommentsRefs) db.rideSegmentComments
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bikeId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bikeId,
                    referencedTable: $$RideLogsTableReferences._bikeIdTable(db),
                    referencedColumn:
                        $$RideLogsTableReferences._bikeIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ridePointsRefs)
                    await $_getPrefetchedData<RideLogRow, $RideLogsTable,
                            RidePointRow>(
                        currentTable: table,
                        referencedTable:
                            $$RideLogsTableReferences._ridePointsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$RideLogsTableReferences(db, table, p0)
                                .ridePointsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.rideLogId == item.id),
                        typedResults: items),
                  if (rideStopsRefs)
                    await $_getPrefetchedData<RideLogRow, $RideLogsTable,
                            RideStopRow>(
                        currentTable: table,
                        referencedTable:
                            $$RideLogsTableReferences._rideStopsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$RideLogsTableReferences(db, table, p0)
                                .rideStopsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.rideLogId == item.id),
                        typedResults: items),
                  if (rideSegmentCommentsRefs)
                    await $_getPrefetchedData<RideLogRow, $RideLogsTable, RideSegmentCommentRow>(
                        currentTable: table,
                        referencedTable: $$RideLogsTableReferences
                            ._rideSegmentCommentsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$RideLogsTableReferences(db, table, p0)
                                .rideSegmentCommentsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.rideLogId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$RideLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RideLogsTable,
    RideLogRow,
    $$RideLogsTableFilterComposer,
    $$RideLogsTableOrderingComposer,
    $$RideLogsTableAnnotationComposer,
    $$RideLogsTableCreateCompanionBuilder,
    $$RideLogsTableUpdateCompanionBuilder,
    (RideLogRow, $$RideLogsTableReferences),
    RideLogRow,
    PrefetchHooks Function(
        {bool bikeId,
        bool ridePointsRefs,
        bool rideStopsRefs,
        bool rideSegmentCommentsRefs})>;
typedef $$RidePointsTableCreateCompanionBuilder = RidePointsCompanion Function({
  Value<int> id,
  required String rideLogId,
  required DateTime recordedAt,
  required double latitude,
  required double longitude,
  required double accuracy,
  Value<bool> afterGap,
});
typedef $$RidePointsTableUpdateCompanionBuilder = RidePointsCompanion Function({
  Value<int> id,
  Value<String> rideLogId,
  Value<DateTime> recordedAt,
  Value<double> latitude,
  Value<double> longitude,
  Value<double> accuracy,
  Value<bool> afterGap,
});

final class $$RidePointsTableReferences
    extends BaseReferences<_$AppDatabase, $RidePointsTable, RidePointRow> {
  $$RidePointsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RideLogsTable _rideLogIdTable(_$AppDatabase db) =>
      db.rideLogs.createAlias('ride_points__ride_log_id__ride_logs__id');

  $$RideLogsTableProcessedTableManager get rideLogId {
    final $_column = $_itemColumn<String>('ride_log_id')!;

    final manager = $$RideLogsTableTableManager($_db, $_db.rideLogs)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rideLogIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$RidePointsTableFilterComposer
    extends Composer<_$AppDatabase, $RidePointsTable> {
  $$RidePointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get accuracy => $composableBuilder(
      column: $table.accuracy, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get afterGap => $composableBuilder(
      column: $table.afterGap, builder: (column) => ColumnFilters(column));

  $$RideLogsTableFilterComposer get rideLogId {
    final $$RideLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rideLogId,
        referencedTable: $db.rideLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideLogsTableFilterComposer(
              $db: $db,
              $table: $db.rideLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RidePointsTableOrderingComposer
    extends Composer<_$AppDatabase, $RidePointsTable> {
  $$RidePointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get accuracy => $composableBuilder(
      column: $table.accuracy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get afterGap => $composableBuilder(
      column: $table.afterGap, builder: (column) => ColumnOrderings(column));

  $$RideLogsTableOrderingComposer get rideLogId {
    final $$RideLogsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rideLogId,
        referencedTable: $db.rideLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideLogsTableOrderingComposer(
              $db: $db,
              $table: $db.rideLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RidePointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RidePointsTable> {
  $$RidePointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<bool> get afterGap =>
      $composableBuilder(column: $table.afterGap, builder: (column) => column);

  $$RideLogsTableAnnotationComposer get rideLogId {
    final $$RideLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rideLogId,
        referencedTable: $db.rideLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.rideLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RidePointsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RidePointsTable,
    RidePointRow,
    $$RidePointsTableFilterComposer,
    $$RidePointsTableOrderingComposer,
    $$RidePointsTableAnnotationComposer,
    $$RidePointsTableCreateCompanionBuilder,
    $$RidePointsTableUpdateCompanionBuilder,
    (RidePointRow, $$RidePointsTableReferences),
    RidePointRow,
    PrefetchHooks Function({bool rideLogId})> {
  $$RidePointsTableTableManager(_$AppDatabase db, $RidePointsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RidePointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RidePointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RidePointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> rideLogId = const Value.absent(),
            Value<DateTime> recordedAt = const Value.absent(),
            Value<double> latitude = const Value.absent(),
            Value<double> longitude = const Value.absent(),
            Value<double> accuracy = const Value.absent(),
            Value<bool> afterGap = const Value.absent(),
          }) =>
              RidePointsCompanion(
            id: id,
            rideLogId: rideLogId,
            recordedAt: recordedAt,
            latitude: latitude,
            longitude: longitude,
            accuracy: accuracy,
            afterGap: afterGap,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String rideLogId,
            required DateTime recordedAt,
            required double latitude,
            required double longitude,
            required double accuracy,
            Value<bool> afterGap = const Value.absent(),
          }) =>
              RidePointsCompanion.insert(
            id: id,
            rideLogId: rideLogId,
            recordedAt: recordedAt,
            latitude: latitude,
            longitude: longitude,
            accuracy: accuracy,
            afterGap: afterGap,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$RidePointsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({rideLogId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (rideLogId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.rideLogId,
                    referencedTable:
                        $$RidePointsTableReferences._rideLogIdTable(db),
                    referencedColumn:
                        $$RidePointsTableReferences._rideLogIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$RidePointsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RidePointsTable,
    RidePointRow,
    $$RidePointsTableFilterComposer,
    $$RidePointsTableOrderingComposer,
    $$RidePointsTableAnnotationComposer,
    $$RidePointsTableCreateCompanionBuilder,
    $$RidePointsTableUpdateCompanionBuilder,
    (RidePointRow, $$RidePointsTableReferences),
    RidePointRow,
    PrefetchHooks Function({bool rideLogId})>;
typedef $$RideStopsTableCreateCompanionBuilder = RideStopsCompanion Function({
  Value<int> id,
  required String rideLogId,
  required DateTime startedAt,
  Value<DateTime?> endedAt,
  required double latitude,
  required double longitude,
  Value<String> memo,
});
typedef $$RideStopsTableUpdateCompanionBuilder = RideStopsCompanion Function({
  Value<int> id,
  Value<String> rideLogId,
  Value<DateTime> startedAt,
  Value<DateTime?> endedAt,
  Value<double> latitude,
  Value<double> longitude,
  Value<String> memo,
});

final class $$RideStopsTableReferences
    extends BaseReferences<_$AppDatabase, $RideStopsTable, RideStopRow> {
  $$RideStopsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RideLogsTable _rideLogIdTable(_$AppDatabase db) =>
      db.rideLogs.createAlias('ride_stops__ride_log_id__ride_logs__id');

  $$RideLogsTableProcessedTableManager get rideLogId {
    final $_column = $_itemColumn<String>('ride_log_id')!;

    final manager = $$RideLogsTableTableManager($_db, $_db.rideLogs)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rideLogIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$RideStopsTableFilterComposer
    extends Composer<_$AppDatabase, $RideStopsTable> {
  $$RideStopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
      column: $table.endedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get memo => $composableBuilder(
      column: $table.memo, builder: (column) => ColumnFilters(column));

  $$RideLogsTableFilterComposer get rideLogId {
    final $$RideLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rideLogId,
        referencedTable: $db.rideLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideLogsTableFilterComposer(
              $db: $db,
              $table: $db.rideLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RideStopsTableOrderingComposer
    extends Composer<_$AppDatabase, $RideStopsTable> {
  $$RideStopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
      column: $table.endedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get memo => $composableBuilder(
      column: $table.memo, builder: (column) => ColumnOrderings(column));

  $$RideLogsTableOrderingComposer get rideLogId {
    final $$RideLogsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rideLogId,
        referencedTable: $db.rideLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideLogsTableOrderingComposer(
              $db: $db,
              $table: $db.rideLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RideStopsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RideStopsTable> {
  $$RideStopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  $$RideLogsTableAnnotationComposer get rideLogId {
    final $$RideLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rideLogId,
        referencedTable: $db.rideLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.rideLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RideStopsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RideStopsTable,
    RideStopRow,
    $$RideStopsTableFilterComposer,
    $$RideStopsTableOrderingComposer,
    $$RideStopsTableAnnotationComposer,
    $$RideStopsTableCreateCompanionBuilder,
    $$RideStopsTableUpdateCompanionBuilder,
    (RideStopRow, $$RideStopsTableReferences),
    RideStopRow,
    PrefetchHooks Function({bool rideLogId})> {
  $$RideStopsTableTableManager(_$AppDatabase db, $RideStopsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RideStopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RideStopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RideStopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> rideLogId = const Value.absent(),
            Value<DateTime> startedAt = const Value.absent(),
            Value<DateTime?> endedAt = const Value.absent(),
            Value<double> latitude = const Value.absent(),
            Value<double> longitude = const Value.absent(),
            Value<String> memo = const Value.absent(),
          }) =>
              RideStopsCompanion(
            id: id,
            rideLogId: rideLogId,
            startedAt: startedAt,
            endedAt: endedAt,
            latitude: latitude,
            longitude: longitude,
            memo: memo,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String rideLogId,
            required DateTime startedAt,
            Value<DateTime?> endedAt = const Value.absent(),
            required double latitude,
            required double longitude,
            Value<String> memo = const Value.absent(),
          }) =>
              RideStopsCompanion.insert(
            id: id,
            rideLogId: rideLogId,
            startedAt: startedAt,
            endedAt: endedAt,
            latitude: latitude,
            longitude: longitude,
            memo: memo,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$RideStopsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({rideLogId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (rideLogId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.rideLogId,
                    referencedTable:
                        $$RideStopsTableReferences._rideLogIdTable(db),
                    referencedColumn:
                        $$RideStopsTableReferences._rideLogIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$RideStopsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RideStopsTable,
    RideStopRow,
    $$RideStopsTableFilterComposer,
    $$RideStopsTableOrderingComposer,
    $$RideStopsTableAnnotationComposer,
    $$RideStopsTableCreateCompanionBuilder,
    $$RideStopsTableUpdateCompanionBuilder,
    (RideStopRow, $$RideStopsTableReferences),
    RideStopRow,
    PrefetchHooks Function({bool rideLogId})>;
typedef $$RideSegmentCommentsTableCreateCompanionBuilder
    = RideSegmentCommentsCompanion Function({
  required String id,
  required String rideLogId,
  required DateTime startAt,
  required DateTime endAt,
  required String body,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$RideSegmentCommentsTableUpdateCompanionBuilder
    = RideSegmentCommentsCompanion Function({
  Value<String> id,
  Value<String> rideLogId,
  Value<DateTime> startAt,
  Value<DateTime> endAt,
  Value<String> body,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$RideSegmentCommentsTableReferences extends BaseReferences<
    _$AppDatabase, $RideSegmentCommentsTable, RideSegmentCommentRow> {
  $$RideSegmentCommentsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $RideLogsTable _rideLogIdTable(_$AppDatabase db) => db.rideLogs
      .createAlias('ride_segment_comments__ride_log_id__ride_logs__id');

  $$RideLogsTableProcessedTableManager get rideLogId {
    final $_column = $_itemColumn<String>('ride_log_id')!;

    final manager = $$RideLogsTableTableManager($_db, $_db.rideLogs)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rideLogIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$RideSegmentCommentsTableFilterComposer
    extends Composer<_$AppDatabase, $RideSegmentCommentsTable> {
  $$RideSegmentCommentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startAt => $composableBuilder(
      column: $table.startAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endAt => $composableBuilder(
      column: $table.endAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$RideLogsTableFilterComposer get rideLogId {
    final $$RideLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rideLogId,
        referencedTable: $db.rideLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideLogsTableFilterComposer(
              $db: $db,
              $table: $db.rideLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RideSegmentCommentsTableOrderingComposer
    extends Composer<_$AppDatabase, $RideSegmentCommentsTable> {
  $$RideSegmentCommentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startAt => $composableBuilder(
      column: $table.startAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endAt => $composableBuilder(
      column: $table.endAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$RideLogsTableOrderingComposer get rideLogId {
    final $$RideLogsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rideLogId,
        referencedTable: $db.rideLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideLogsTableOrderingComposer(
              $db: $db,
              $table: $db.rideLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RideSegmentCommentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RideSegmentCommentsTable> {
  $$RideSegmentCommentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endAt =>
      $composableBuilder(column: $table.endAt, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$RideLogsTableAnnotationComposer get rideLogId {
    final $$RideLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rideLogId,
        referencedTable: $db.rideLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RideLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.rideLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RideSegmentCommentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RideSegmentCommentsTable,
    RideSegmentCommentRow,
    $$RideSegmentCommentsTableFilterComposer,
    $$RideSegmentCommentsTableOrderingComposer,
    $$RideSegmentCommentsTableAnnotationComposer,
    $$RideSegmentCommentsTableCreateCompanionBuilder,
    $$RideSegmentCommentsTableUpdateCompanionBuilder,
    (RideSegmentCommentRow, $$RideSegmentCommentsTableReferences),
    RideSegmentCommentRow,
    PrefetchHooks Function({bool rideLogId})> {
  $$RideSegmentCommentsTableTableManager(
      _$AppDatabase db, $RideSegmentCommentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RideSegmentCommentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RideSegmentCommentsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RideSegmentCommentsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> rideLogId = const Value.absent(),
            Value<DateTime> startAt = const Value.absent(),
            Value<DateTime> endAt = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RideSegmentCommentsCompanion(
            id: id,
            rideLogId: rideLogId,
            startAt: startAt,
            endAt: endAt,
            body: body,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String rideLogId,
            required DateTime startAt,
            required DateTime endAt,
            required String body,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              RideSegmentCommentsCompanion.insert(
            id: id,
            rideLogId: rideLogId,
            startAt: startAt,
            endAt: endAt,
            body: body,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$RideSegmentCommentsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({rideLogId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (rideLogId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.rideLogId,
                    referencedTable: $$RideSegmentCommentsTableReferences
                        ._rideLogIdTable(db),
                    referencedColumn: $$RideSegmentCommentsTableReferences
                        ._rideLogIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$RideSegmentCommentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RideSegmentCommentsTable,
    RideSegmentCommentRow,
    $$RideSegmentCommentsTableFilterComposer,
    $$RideSegmentCommentsTableOrderingComposer,
    $$RideSegmentCommentsTableAnnotationComposer,
    $$RideSegmentCommentsTableCreateCompanionBuilder,
    $$RideSegmentCommentsTableUpdateCompanionBuilder,
    (RideSegmentCommentRow, $$RideSegmentCommentsTableReferences),
    RideSegmentCommentRow,
    PrefetchHooks Function({bool rideLogId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BikesTableTableManager get bikes =>
      $$BikesTableTableManager(_db, _db.bikes);
  $$MaintenanceCategoriesTableTableManager get maintenanceCategories =>
      $$MaintenanceCategoriesTableTableManager(_db, _db.maintenanceCategories);
  $$MaintenanceRecordsTableTableManager get maintenanceRecords =>
      $$MaintenanceRecordsTableTableManager(_db, _db.maintenanceRecords);
  $$MaintenanceCommentsTableTableManager get maintenanceComments =>
      $$MaintenanceCommentsTableTableManager(_db, _db.maintenanceComments);
  $$FuelRecordsTableTableManager get fuelRecords =>
      $$FuelRecordsTableTableManager(_db, _db.fuelRecords);
  $$MileageOverduesTableTableManager get mileageOverdues =>
      $$MileageOverduesTableTableManager(_db, _db.mileageOverdues);
  $$RideLogsTableTableManager get rideLogs =>
      $$RideLogsTableTableManager(_db, _db.rideLogs);
  $$RidePointsTableTableManager get ridePoints =>
      $$RidePointsTableTableManager(_db, _db.ridePoints);
  $$RideStopsTableTableManager get rideStops =>
      $$RideStopsTableTableManager(_db, _db.rideStops);
  $$RideSegmentCommentsTableTableManager get rideSegmentComments =>
      $$RideSegmentCommentsTableTableManager(_db, _db.rideSegmentComments);
}
