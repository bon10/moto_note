import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../bikes/providers/bike_provider.dart';

/// バイクが 0 件のときに、ほかの画面より先に出すバイク登録の入口。
///
/// バイクが無いとどの記録も付けられないため、飛ばすボタンは置かない。
/// バイクの譲渡を実装したら「前の持ち主から履歴を受け取る」をここに足す
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 登録フォームから戻ってきた時点でバイクがあれば、ホームへ進める
    ref.listen(bikeListProvider, (_, next) {
      if ((next.valueOrNull ?? []).isNotEmpty) context.go('/');
    });

    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(Icons.motorcycle,
                  size: 96, color: theme.colorScheme.primary),
              const SizedBox(height: 24),
              Text(
                'MotoNote へようこそ',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text(
                'メンテナンス・給油・走った道を、バイクごとに記録します。'
                '記録はこの端末の中だけに保存します。\n'
                'はじめに、記録するバイクを登録してください。',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => context.push('/bikes/new'),
                icon: const Icon(Icons.add),
                label: const Text('自分で登録する'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                  textStyle: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
