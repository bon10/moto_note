import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../settings/providers/main_bike_provider.dart';
import 'record_kind.dart';
import 'record_usage.dart';

/// 記録を追加する ＋ ボタン。押すと記録の種類のメニューを開く。
///
/// グローブでの押し間違いで記録画面に進まないよう、1 回目のタップではメニューを開くだけにする
class RecordMenuButton extends ConsumerStatefulWidget {
  /// 入力画面で最初から選んでおくバイク。バイク詳細の画面ではそのバイクを渡す。
  /// null なら、メインのバイク、直前に記録したバイクの順に選ぶ（[RecordUsage.defaultBikeId]）
  final String? bikeId;

  const RecordMenuButton({super.key, this.bikeId});

  @override
  ConsumerState<RecordMenuButton> createState() => _RecordMenuButtonState();
}

class _RecordMenuButtonState extends ConsumerState<RecordMenuButton> {
  final _buttonKey = GlobalKey();
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    _opening = true;
    try {
      final mainBikeId = await ref.read(mainBikeProvider.future);
      final usage = await ref
          .read(recordUsageRepositoryProvider)
          .load(mainBikeId: mainBikeId);
      if (!mounted) return;
      final box = _buttonKey.currentContext!.findRenderObject() as RenderBox;
      final buttonRect = box.localToGlobal(Offset.zero) & box.size;

      final kind = await showGeneralDialog<RecordKind>(
        context: context,
        barrierDismissible: true,
        barrierLabel: '閉じる',
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 150),
        pageBuilder: (context, _, __) => _RecordMenu(
          buttonRect: buttonRect,
          kinds: orderRecordKinds(usage.recentCounts),
        ),
      );
      if (kind == null || !mounted) return;
      _start(kind, widget.bikeId ?? usage.defaultBikeId);
    } finally {
      _opening = false;
    }
  }

  void _start(RecordKind kind, String? bikeId) {
    final query = bikeId == null ? '' : '?bikeId=$bikeId';
    switch (kind) {
      case RecordKind.maintenance:
        context.push('/maintenance/new$query');
      case RecordKind.fuel:
        context.push('/fuel/new$query');
      case RecordKind.rideLog:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('移動ログは準備中です')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      key: _buttonKey,
      heroTag: null,
      onPressed: _open,
      tooltip: '記録する',
      child: const Icon(Icons.add),
    );
  }
}

/// ＋ ボタンの上に記録の種類を縦に並べたメニュー。
///
/// よく使う種類ほど ＋ ボタンの近く（下）に置く
class _RecordMenu extends StatelessWidget {
  final Rect buttonRect;
  final List<RecordKind> kinds;

  const _RecordMenu({required this.buttonRect, required this.kinds});

  static IconData _icon(RecordKind kind) => switch (kind) {
        RecordKind.rideLog => Icons.route,
        RecordKind.fuel => Icons.local_gas_station,
        RecordKind.maintenance => Icons.build,
      };

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final scheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        Positioned(
          right: screen.width - buttonRect.right,
          bottom: screen.height - buttonRect.bottom,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final kind in kinds.reversed) ...[
                _MenuItem(
                  label: kind == RecordKind.rideLog
                      ? '${kind.label}（準備中）'
                      : kind.label,
                  icon: _icon(kind),
                  onTap: () => Navigator.of(context).pop(kind),
                ),
                // グローブで隣の項目を押さないよう、間隔を広めにとる
                const SizedBox(height: 16),
              ],
              SizedBox.fromSize(
                size: buttonRect.size,
                child: FloatingActionButton(
                  heroTag: null,
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: '閉じる',
                  backgroundColor: scheme.primaryContainer,
                  child: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // 文字の部分も押せるよう、ラベルとアイコンを 1 つのボタンにする
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56, minWidth: 180),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(label, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(width: 12),
              Icon(icon, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
