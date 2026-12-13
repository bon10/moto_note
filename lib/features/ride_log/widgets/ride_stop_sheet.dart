import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../models/ride_log.dart';
import '../providers/ride_log_provider.dart';
import '../ride_math.dart';

/// 停車の始まりの時刻と長さを「14:44 〜 14:59（15分）」のように表す。
/// まだ動き出していない停車は長さが決まらないため「14:44 〜（停車中）」とする
String formatRideStopTime(RideStop stop) {
  final format = DateFormat('H:mm');
  final start = format.format(stop.startedAt);
  final end = stop.endedAt;
  if (end == null) return '$start 〜（停車中）';
  return '$start 〜 ${format.format(end)}'
      '（${formatRideDuration(end.difference(stop.startedAt))}）';
}

/// 停車 1 回分の行。時刻・長さ・メモを出し、タップするとメモを書く画面を開く
class RideStopTile extends StatelessWidget {
  final RideStop stop;
  final VoidCallback onTap;

  const RideStopTile({super.key, required this.stop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: const Icon(Icons.local_parking),
      title: Text(formatRideStopTime(stop)),
      subtitle: stop.memo.isEmpty
          ? null
          : Text(stop.memo, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.edit_note),
      onTap: onTap,
    );
  }
}

/// 地図の P の印や一覧の行から、停車のメモを書く画面を下から出す。
///
/// [stops] が 2 件以上のとき（地図で印が重なっているとき）は、先にどの停車かを選ばせる。
/// 重なった印は上の 1 つしか押せず、下の停車を地図から選べないため
Future<void> openRideStops(BuildContext context, List<RideStop> stops) async {
  if (stops.isEmpty) return;
  var stop = stops.first;
  if (stops.length > 1) {
    final picked = await showModalBottomSheet<RideStop>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('近くに停車が ${stops.length} 回あります',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final s in stops)
                    RideStopTile(
                      stop: s,
                      onTap: () => Navigator.of(context).pop(s),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    stop = picked;
  }
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    // キーボードが出ても入力欄と保存ボタンが隠れない高さにするため
    isScrollControlled: true,
    builder: (context) => _StopMemoSheet(stop: stop),
  );
}

class _StopMemoSheet extends ConsumerStatefulWidget {
  final RideStop stop;

  const _StopMemoSheet({required this.stop});

  @override
  ConsumerState<_StopMemoSheet> createState() => _StopMemoSheetState();
}

class _StopMemoSheetState extends ConsumerState<_StopMemoSheet> {
  late final _controller = TextEditingController(text: widget.stop.memo);
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref
        .read(rideLogRepositoryProvider)
        .saveStopMemo(widget.stop.id, _controller.text);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.local_parking,
                    color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Text('停車', style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 4),
            Text(formatRideStopTime(widget.stop),
                style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              // メモがまだ無い停車は書くために開くので、すぐ入力できるようにする
              autofocus: widget.stop.memo.isEmpty,
              // 1 行にして、キーボードの完了キーで保存できるようにする。
              // iOS の複数行の入力欄には閉じるキーが無いため
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'メモ',
                hintText: '例：クレープ、トイレ休憩',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('保存'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
