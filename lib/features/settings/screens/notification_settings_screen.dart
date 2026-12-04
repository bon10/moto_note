import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/notification_service.dart';
import '../../maintenance/reminder_scheduler.dart';
import '../providers/mileage_follow_up_provider.dart';

/// 通知設定画面
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(mileageNotifyEnabledProvider).value ?? true;
    final days = ref.watch(mileageFollowUpDaysProvider).value ??
        MileageFollowUpDaysNotifier.defaultDays;
    final time = ref.watch(mileageNotifyTimeProvider).value ??
        MileageNotifyTimeNotifier.defaultTime;
    final timing = ref.watch(mileageNotifyTimingProvider).value ??
        MileageNotifyTiming.scheduled;
    final scheduled = enabled && timing == MileageNotifyTiming.scheduled;
    final theme = Theme.of(context);
    final scheduler = ref.read(reminderSchedulerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('通知')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              '走行距離が各メンテナンス項目の次回の目安距離を超えると、'
              'その項目のメンテナンスを確認するお知らせをアプリのホーム上部に表示します。\n'
              'ここでは、それに加えて端末にもプッシュ通知するかを設定します。\n'
              '端末への通知は 1 回だけです。',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          SwitchListTile(
            title: const Text('端末にプッシュ通知する'),
            value: enabled,
            onChanged: (on) async {
              await ref.read(mileageNotifyEnabledProvider.notifier).set(on);
              await scheduler.refreshAll();
            },
          ),
          if (enabled) const _SystemNotificationWarning(),
          RadioGroup<MileageNotifyTiming>(
            groupValue: timing,
            onChanged: (value) async {
              if (value == null || value == timing) return;
              await ref.read(mileageNotifyTimingProvider.notifier).set(value);
              await scheduler.refreshAll();
            },
            child: Column(
              children: [
                RadioListTile<MileageNotifyTiming>(
                  enabled: enabled,
                  value: MileageNotifyTiming.immediate,
                  title: const Text('即時通知'),
                  subtitle: const Text('保存した走行距離が目安距離を超えたとき、その場で通知します'),
                ),
                RadioListTile<MileageNotifyTiming>(
                  enabled: enabled,
                  value: MileageNotifyTiming.scheduled,
                  title: const Text('日時指定通知'),
                  subtitle: const Text('走行距離が目安距離を超えた日から数えて、下で選んだ日と時刻に通知します。'
                      'それまでにその項目を記録すれば通知しません'),
                ),
              ],
            ),
          ),
          ListTile(
            enabled: scheduled,
            title: const Text('通知する日'),
            subtitle: Text('超えた日の $days 日後'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _chooseDays(context, ref, days),
          ),
          ListTile(
            enabled: scheduled,
            title: const Text('通知する時刻'),
            subtitle: Text(_formatTime(time)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _chooseTime(context, ref, time),
          ),
        ],
      ),
    );
  }

  Future<void> _chooseDays(BuildContext context, WidgetRef ref, int current) async {
    final chosen = await showDialog<int>(
      context: context,
      builder: (context) => _DaysDialog(initial: current),
    );
    if (chosen == null || chosen == current) return;
    await ref.read(mileageFollowUpDaysProvider.notifier).set(chosen);
    // 予約済みの通知を新しい日数で作り直す
    await ref.read(reminderSchedulerProvider).refreshAll();
  }

  Future<void> _chooseTime(BuildContext context, WidgetRef ref, TimeOfDay current) async {
    final chosen = await showDialog<TimeOfDay>(
      context: context,
      builder: (context) => _TimeDialog(initial: current),
    );
    if (chosen == null || chosen == current) return;
    await ref.read(mileageNotifyTimeProvider.notifier).set(chosen);
    // 予約済みの通知を新しい時刻で作り直す
    await ref.read(reminderSchedulerProvider).refreshAll();
  }
}

/// 端末の設定でこのアプリの通知が許可されているか。
/// 設定アプリで変えて戻ってきたときに読み直せるよう、画面を離れたら捨てる
final _systemNotificationsAllowedProvider = FutureProvider.autoDispose<bool?>(
    (ref) => NotificationService.instance.areNotificationsAllowed());

/// 「端末にプッシュ通知する」をオンにしていても、端末の設定で通知を止めていれば届かないため、その旨と設定を開くボタンを出す
class _SystemNotificationWarning extends ConsumerStatefulWidget {
  const _SystemNotificationWarning();

  @override
  ConsumerState<_SystemNotificationWarning> createState() =>
      _SystemNotificationWarningState();
}

class _SystemNotificationWarningState extends ConsumerState<_SystemNotificationWarning> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // 設定アプリから戻ってきたときに、許可の状態を読み直す
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(_systemNotificationsAllowedProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allowed = ref.watch(_systemNotificationsAllowedProvider).value;
    if (allowed != false) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(Icons.notifications_off, color: colors.error),
      title: Text(
        '端末の設定で、このアプリの通知がオフになっています',
        style: TextStyle(color: colors.error),
      ),
      trailing: TextButton(
        onPressed: NotificationService.instance.openNotificationSettings,
        child: const Text('設定を開く'),
      ),
    );
  }
}

String _formatTime(TimeOfDay time) =>
    '${time.hour}:${time.minute.toString().padLeft(2, '0')}';

class _TimeDialog extends StatefulWidget {
  const _TimeDialog({required this.initial});

  final TimeOfDay initial;

  @override
  State<_TimeDialog> createState() => _TimeDialogState();
}

class _TimeDialogState extends State<_TimeDialog> {
  static const _minuteInterval = 10;

  // ピッカーは分の刻みに合わない初期値を受け付けないため、刻みに切り捨てる
  late TimeOfDay _time = TimeOfDay(
    hour: widget.initial.hour,
    minute: widget.initial.minute ~/ _minuteInterval * _minuteInterval,
  );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('通知する時刻'),
      content: SizedBox(
        height: 180,
        width: 240,
        child: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.time,
          use24hFormat: true,
          minuteInterval: _minuteInterval,
          initialDateTime: DateTime(2000, 1, 1, _time.hour, _time.minute),
          onDateTimeChanged: (d) =>
              setState(() => _time = TimeOfDay(hour: d.hour, minute: d.minute)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _time),
          child: const Text('決定'),
        ),
      ],
    );
  }
}

class _DaysDialog extends StatefulWidget {
  const _DaysDialog({required this.initial});

  final int initial;

  @override
  State<_DaysDialog> createState() => _DaysDialogState();
}

class _DaysDialogState extends State<_DaysDialog> {
  late int _days = widget.initial;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('通知する日'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('走行距離がメンテナンス項目の次回の目安距離を超えた日から数えます。それまでに記録すれば通知しません。'),
          const SizedBox(height: 16),
          Text('$_days 日後', style: Theme.of(context).textTheme.titleLarge),
          Slider(
            value: _days.toDouble(),
            min: MileageFollowUpDaysNotifier.minDays.toDouble(),
            max: MileageFollowUpDaysNotifier.maxDays.toDouble(),
            divisions: MileageFollowUpDaysNotifier.maxDays -
                MileageFollowUpDaysNotifier.minDays,
            label: '$_days 日後',
            onChanged: (v) => setState(() => _days = v.round()),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _days),
          child: const Text('決定'),
        ),
      ],
    );
  }
}
