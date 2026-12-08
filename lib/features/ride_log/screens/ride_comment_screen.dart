import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/ride_log.dart';
import '../providers/ride_log_provider.dart';
import '../ride_math.dart';
import '../widgets/ride_route_map.dart';

/// 移動ログの区間を選んで感想を付ける画面。[commentId] があれば編集する
class RideCommentScreen extends ConsumerStatefulWidget {
  final String rideId;
  final String? commentId;

  const RideCommentScreen({super.key, required this.rideId, this.commentId});

  @override
  ConsumerState<RideCommentScreen> createState() => _RideCommentScreenState();
}

class _RideCommentScreenState extends ConsumerState<RideCommentScreen> {
  final _bodyController = TextEditingController();
  RangeValues? _range;
  RideSegmentComment? _original;
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  /// 点と既存の感想が読み込めたら、選ぶ範囲と本文の初期値を決める
  void _initialize(List<RidePoint> points, List<RideSegmentComment> comments) {
    if (_initialized || points.length < 2) return;
    _initialized = true;
    final original =
        comments.where((c) => c.id == widget.commentId).firstOrNull;
    _original = original;
    if (original == null) {
      _range = RangeValues(0, (points.length - 1).toDouble());
      return;
    }
    _bodyController.text = original.body;
    int indexAt(DateTime t) {
      final i = points.indexWhere((p) => !p.recordedAt.isBefore(t));
      return i < 0 ? points.length - 1 : i;
    }

    _range = RangeValues(indexAt(original.startAt).toDouble(),
        indexAt(original.endAt).toDouble());
  }

  Future<void> _save(List<RidePoint> points) async {
    final range = _range;
    final body = _bodyController.text.trim();
    if (range == null || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('感想を入力してください')),
      );
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    await ref.read(rideLogRepositoryProvider).saveComment(RideSegmentComment(
          id: _original?.id ?? '',
          rideLogId: widget.rideId,
          startAt: points[range.start.round()].recordedAt,
          endAt: points[range.end.round()].recordedAt,
          body: body,
          createdAt: _original?.createdAt ?? now,
          updatedAt: now,
        ));
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('感想を削除'),
        content: const Text('この区間の感想を削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('削除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(rideLogRepositoryProvider).deleteComment(widget.commentId!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final pointsAsync = ref.watch(ridePointsProvider(widget.rideId));
    final commentsAsync = ref.watch(rideCommentsProvider(widget.rideId));
    final points = pointsAsync.value;
    final comments = commentsAsync.value;
    if (points != null && comments != null) _initialize(points, comments);
    final range = _range;
    final isEditing = widget.commentId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '区間の感想を編集' : '区間に感想を付ける'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: '削除',
              onPressed: _saving ? null : _delete,
            ),
          TextButton(
            onPressed: _saving || points == null ? null : () => _save(points),
            child: const Text('保存'),
          ),
        ],
      ),
      body: points == null || range == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              // iOS の数字キーボードと複数行の入力欄には閉じるキーが無いため、スクロールで閉じる。
              // 入力欄の外をタップして閉じる方式にしないのは、ボタンなどの押し間違いを避けるため
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                SizedBox(
                  height: 300,
                  child: RideRouteMap(
                    points: points,
                    highlight: (
                      points[range.start.round()].recordedAt,
                      points[range.end.round()].recordedAt,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Text(_rangeLabel(points, range),
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                RangeSlider(
                  values: range,
                  min: 0,
                  max: (points.length - 1).toDouble(),
                  divisions: points.length - 1,
                  onChanged: (v) => setState(() => _range = v),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('つまみを動かして、感想を付ける区間を選んでください。地図ではオレンジで表示します',
                      style: Theme.of(context).textTheme.bodySmall),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _bodyController,
                    decoration: const InputDecoration(
                      labelText: '感想',
                      hintText: '例：ここはワインディングがよい',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 4,
                  ),
                ),
              ],
            ),
    );
  }

  String _rangeLabel(List<RidePoint> points, RangeValues range) {
    final start = range.start.round();
    final end = range.end.round();
    final format = DateFormat('H:mm');
    final distance = pathDistanceMeters(points.sublist(start, end + 1));
    return '${format.format(points[start].recordedAt)} 〜 '
        '${format.format(points[end].recordedAt)}（${formatRideDistance(distance)}）';
  }
}
