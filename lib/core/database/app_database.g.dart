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
  late final GeneratedColumn<int> currentMileage = GeneratedColumn<int>(
      'current_mileage', aliasedName, false,
      type: DriftSqlType.int,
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
      currentMileage: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}current_mileage'])!,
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
  final int currentMileage;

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
    map['current_mileage'] = Variable<int>(currentMileage);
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
      currentMileage: serializer.fromJson<int>(json['currentMileage']),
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
      'currentMileage': serializer.toJson<int>(currentMileage),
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
          int? currentMileage,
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
  final Value<int> currentMileage;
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
    Expression<int>? currentMileage,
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
      Value<int>? currentMileage,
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
      map['current_mileage'] = Variable<int>(currentMileage.value);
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BikesTable bikes = $BikesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [bikes];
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
  Value<int> currentMileage,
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
  Value<int> currentMileage,
  Value<String?> imageFileName,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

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

  ColumnFilters<int> get currentMileage => $composableBuilder(
      column: $table.currentMileage,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageFileName => $composableBuilder(
      column: $table.imageFileName, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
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

  ColumnOrderings<int> get currentMileage => $composableBuilder(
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

  GeneratedColumn<int> get currentMileage => $composableBuilder(
      column: $table.currentMileage, builder: (column) => column);

  GeneratedColumn<String> get imageFileName => $composableBuilder(
      column: $table.imageFileName, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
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
    (BikeRow, BaseReferences<_$AppDatabase, $BikesTable, BikeRow>),
    BikeRow,
    PrefetchHooks Function()> {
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
            Value<int> currentMileage = const Value.absent(),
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
            Value<int> currentMileage = const Value.absent(),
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
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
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
    (BikeRow, BaseReferences<_$AppDatabase, $BikesTable, BikeRow>),
    BikeRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BikesTableTableManager get bikes =>
      $$BikesTableTableManager(_db, _db.bikes);
}
