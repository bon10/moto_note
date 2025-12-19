import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/bike.dart';
import '../../../core/providers/auth_provider.dart';

/// バイク一覧を取得するプロバイダー
final bikeListProvider = StreamProvider<List<Bike>>((ref) {
  final userId = ref.watch(userIdProvider);
  if (userId == null) {
    return Stream.value([]);
  }

  final client = ref.watch(supabaseClientProvider);
  return client
      .from('bikes')
      .stream(primaryKey: ['id'])
      .eq('user_id', userId)
      .order('created_at', ascending: false)
      .map((data) => data.map((json) => Bike.fromJson(json)).toList());
});

/// 特定のバイクを取得するプロバイダー
final bikeProvider = StreamProvider.family<Bike?, String>((ref, bikeId) {
  final client = ref.watch(supabaseClientProvider);
  return client
      .from('bikes')
      .stream(primaryKey: ['id'])
      .eq('id', bikeId)
      .map((data) => data.isEmpty ? null : Bike.fromJson(data.first));
});

/// バイク操作を提供するプロバイダー
final bikeRepositoryProvider = Provider<BikeRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final userId = ref.watch(userIdProvider);
  return BikeRepository(client: client, userId: userId);
});

/// バイクのCRUD操作を行うリポジトリ
class BikeRepository {
  final SupabaseClient client;
  final String? userId;

  BikeRepository({
    required this.client,
    required this.userId,
  });

  /// バイクを作成
  Future<Bike> createBike(Bike bike) async {
    if (userId == null) {
      throw Exception('ユーザーIDが取得できません');
    }

    final bikeData = bike.toInsertJson();
    bikeData['user_id'] = userId;

    final response = await client
        .from('bikes')
        .insert(bikeData)
        .select()
        .single();

    return Bike.fromJson(response);
  }

  /// バイクを更新
  Future<Bike> updateBike(Bike bike) async {
    if (userId == null) {
      throw Exception('ユーザーIDが取得できません');
    }

    final updateData = bike.toJson();
    updateData.remove('id');
    updateData.remove('user_id');
    updateData.remove('created_at');
    updateData.remove('updated_at');

    final response = await client
        .from('bikes')
        .update(updateData)
        .eq('id', bike.id)
        .eq('user_id', userId)
        .select()
        .single();

    return Bike.fromJson(response);
  }

  /// バイクを削除
  Future<void> deleteBike(String bikeId) async {
    if (userId == null) {
      throw Exception('ユーザーIDが取得できません');
    }

    await client
        .from('bikes')
        .delete()
        .eq('id', bikeId)
        .eq('user_id', userId);
  }

  /// バイクの走行距離を更新
  Future<void> updateMileage(String bikeId, int mileage) async {
    if (userId == null) {
      throw Exception('ユーザーIDが取得できません');
    }

    await client
        .from('bikes')
        .update({'current_mileage': mileage})
        .eq('id', bikeId)
        .eq('user_id', userId);
  }
}
