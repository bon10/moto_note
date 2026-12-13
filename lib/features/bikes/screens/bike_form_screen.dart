import '../../../core/utils/distance.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../models/bike.dart';
import '../providers/bike_provider.dart';
import '../../../core/services/image_store.dart';
import '../../maintenance/reminder_scheduler.dart';
import '../../maintenance/reminder.dart';
import '../../maintenance/widgets/mileage_overdue_banner.dart';

/// バイク登録・編集フォーム画面
class BikeFormScreen extends ConsumerStatefulWidget {
  final String? bikeId; // nullの場合は新規登録

  const BikeFormScreen({
    super.key,
    this.bikeId,
  });

  @override
  ConsumerState<BikeFormScreen> createState() => _BikeFormScreenState();
}

class _BikeFormScreenState extends ConsumerState<BikeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _manufacturerController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _displacementController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _licensePlateController = TextEditingController();
  final _vinController = TextEditingController();
  final _colorController = TextEditingController();
  final _mileageController = TextEditingController();

  DateTime? _purchaseDate;
  File? _imageFile;
  String? _existingImageFileName;
  bool _isLoading = false;
  Bike? _originalBike;

  @override
  void initState() {
    super.initState();
    if (widget.bikeId != null) {
      _loadBike();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _manufacturerController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _displacementController.dispose();
    _purchasePriceController.dispose();
    _licensePlateController.dispose();
    _vinController.dispose();
    _colorController.dispose();
    _mileageController.dispose();
    super.dispose();
  }

  Future<void> _loadBike() async {
    if (widget.bikeId == null) return;

    final bike = await ref.read(bikeProvider(widget.bikeId!).future);
    if (bike != null) {
      setState(() {
        _originalBike = bike;
        _nameController.text = bike.name;
        _manufacturerController.text = bike.manufacturer ?? '';
        _modelController.text = bike.model;
        _yearController.text = bike.year?.toString() ?? '';
        _displacementController.text = bike.displacement?.toString() ?? '';
        _purchaseDate = bike.purchaseDate;
        _purchasePriceController.text = bike.purchasePrice?.toString() ?? '';
        _licensePlateController.text = bike.licensePlate ?? '';
        _vinController.text = bike.vin ?? '';
        _colorController.text = bike.color ?? '';
        _mileageController.text = formatDistanceKmInput(bike.currentMileage);
        _existingImageFileName = bike.imageFileName;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.bikeId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'バイクを編集' : 'バイクを登録'),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _saveBike,
              child: const Text('保存'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          // iOS の数字キーボードと複数行の入力欄には閉じるキーが無いため、スクロールで閉じる。
          // 入力欄の外をタップして閉じる方式にしないのは、ボタンなどの押し間違いを避けるため
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(16),
          children: [
            // 画像選択
            _buildImagePicker(),
            const SizedBox(height: 24),

            // 必須項目
            Text(
              '基本情報（必須）',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'バイク名（ニックネーム）',
                hintText: '例: 愛車のCB',
                prefixIcon: Icon(Icons.motorcycle),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'バイク名を入力してください';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _manufacturerController,
              decoration: const InputDecoration(
                labelText: 'メーカー',
                hintText: '例: Honda',
                prefixIcon: Icon(Icons.business),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _modelController,
              decoration: const InputDecoration(
                labelText: '車種名',
                hintText: '例: CB400SF',
                prefixIcon: Icon(Icons.directions_bike),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '車種名を入力してください';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),

            // 任意項目
            Text(
              '詳細情報（任意）',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _yearController,
              decoration: const InputDecoration(
                labelText: '年式',
                hintText: '例: 2023',
                prefixIcon: Icon(Icons.calendar_today),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _displacementController,
              decoration: const InputDecoration(
                labelText: '排気量（cc）',
                hintText: '例: 400',
                prefixIcon: Icon(Icons.speed),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // 購入日
            InkWell(
              onTap: _selectPurchaseDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: '購入日',
                  prefixIcon: Icon(Icons.shopping_cart),
                ),
                child: Text(
                  _purchaseDate != null
                      ? DateFormat('yyyy年MM月dd日').format(_purchaseDate!)
                      : '未設定',
                ),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _purchasePriceController,
              decoration: const InputDecoration(
                labelText: '購入価格（円）',
                hintText: '例: 500000',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _mileageController,
              decoration: const InputDecoration(
                labelText: '現在の走行距離（km）',
                hintText: '例: 5000',
                prefixIcon: Icon(Icons.route),
              ),
              keyboardType: distanceKmKeyboardType,
              inputFormatters: [distanceKmInputFormatter],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _licensePlateController,
              decoration: const InputDecoration(
                labelText: 'ナンバープレート',
                hintText: '例: 品川 500 あ 12-34',
                prefixIcon: Icon(Icons.credit_card),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _vinController,
              decoration: const InputDecoration(
                labelText: '車台番号',
                prefixIcon: Icon(Icons.confirmation_number),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _colorController,
              decoration: const InputDecoration(
                labelText: 'カラー',
                hintText: '例: レッド',
                prefixIcon: Icon(Icons.palette),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'バイク画像',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        if (_imageFile != null || _existingImageFileName != null)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _imageFile != null
                    ? Image.file(
                        _imageFile!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Image.file(
                        ImageStore.instance
                            .bikeImageFile(_existingImageFileName!),
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    setState(() {
                      _imageFile = null;
                      _existingImageFileName = null;
                    });
                  },
                ),
              ),
            ],
          )
        else
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.motorcycle,
              size: 80,
              color: Colors.grey[400],
            ),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text('カメラ'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('ギャラリー'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _existingImageFileName = null;
      });
    }
  }

  Future<void> _selectPurchaseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _purchaseDate = picked;
      });
    }
  }

  Future<void> _saveBike() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? imageFileName = _existingImageFileName;
      if (_imageFile != null) {
        imageFileName = await ImageStore.instance.saveBikeImage(_imageFile!);
      }

      // 新規作成時の id・作成日時はリポジトリが採番し直す
      final bike = Bike(
        id: widget.bikeId ?? '',
        name: _nameController.text.trim(),
        manufacturer: _manufacturerController.text.trim().isEmpty
            ? null
            : _manufacturerController.text.trim(),
        model: _modelController.text.trim(),
        year: _yearController.text.isEmpty
            ? null
            : int.tryParse(_yearController.text),
        displacement: _displacementController.text.isEmpty
            ? null
            : int.tryParse(_displacementController.text),
        purchaseDate: _purchaseDate,
        purchasePrice: _purchasePriceController.text.isEmpty
            ? null
            : int.tryParse(_purchasePriceController.text),
        licensePlate: _licensePlateController.text.trim().isEmpty
            ? null
            : _licensePlateController.text.trim(),
        vin: _vinController.text.trim().isEmpty
            ? null
            : _vinController.text.trim(),
        color: _colorController.text.trim().isEmpty
            ? null
            : _colorController.text.trim(),
        currentMileage: _mileageController.text.isEmpty
            ? 0
            : double.tryParse(_mileageController.text) ?? 0,
        imageFileName: imageFileName,
        createdAt: _originalBike?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repository = ref.read(bikeRepositoryProvider);

      var newlyOverdue = <MaintenanceReminder>[];
      if (widget.bikeId != null) {
        // 更新
        await repository.updateBike(bike);
        // 走行距離を変えた場合に、距離で決まるメンテナンスの時期を判定し直す
        newlyOverdue =
            await ref.read(reminderSchedulerProvider).refreshBike(bike.id);
      } else {
        // 新規作成（記録がまだ無いので通知の予約は不要）
        await repository.createBike(bike);
      }

      // 差し替え・削除された古い画像は、DB の保存が成功してから消す。
      // 先に消すと、保存に失敗したときに元の画像まで失われるため
      final oldImageFileName = _originalBike?.imageFileName;
      if (oldImageFileName != null && oldImageFileName != imageFileName) {
        await ImageStore.instance.deleteBikeImage(oldImageFileName);
      }

      if (mounted) {
        context.pop();
        showSavedSnackBar(
          context,
          widget.bikeId != null ? 'バイク情報を更新しました' : 'バイクを登録しました',
          newlyOverdue,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存に失敗しました: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
