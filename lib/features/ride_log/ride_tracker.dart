import 'dart:async';

import 'package:flutter/services.dart';

/// 端末の位置情報の許可
enum LocationAuthorization {
  /// まだ尋ねていない
  notDetermined,

  /// このアプリに位置情報が許可されていない
  denied,

  /// 端末全体の位置情報サービスがオフ。このアプリの許可にかかわらず位置を取れない
  servicesOff,

  /// 使用中のみ許可。アプリが裏に回っても記録は続くが、アプリが終了されると次に開くまで再開しない
  whenInUse,

  /// 常に許可。アプリが終了されても、iOS がアプリを起動し直して記録を再開する
  always;

  bool get canRecord => this == whenInUse || this == always;
}

/// 停車と判定する条件などの、位置の取り方の設定
class RideTrackingConfig {
  /// 位置を取る間隔（m）。この距離を動くたびに 1 点取る
  final double distanceFilterMeters;

  /// 誤差がこれより大きい位置は捨てる（m）
  final double maxAccuracyMeters;

  /// 直前に記録した位置からこの速さ（m/秒）より速く動いたことになる位置は、ズレとみなして捨てる
  final double maxSpeedMetersPerSecond;

  /// この半径（m）の中に [stopAfter] とどまったら停車とする
  final double stopRadiusMeters;
  final Duration stopAfter;

  /// 停車した地点からこの距離（m）より離れたら、走り出したかを確かめ始める
  final double resumeRadiusMeters;

  /// [departWithin] の間に [departDistanceMeters] 以上進んだら、走り出したとする。
  /// 記録を始めたあとは、それより前の位置と停車を、自宅や店で待っていた間やバイクまで歩いた間のものとして捨てる。
  /// 停車のあとは、それまでを停車とし、停車中に歩いた位置は記録しない
  final double departDistanceMeters;
  final Duration departWithin;

  /// 記録を始めてからこの時間、一度も走り出さなければ、記録をやめて残さない
  final Duration abandonAfter;

  const RideTrackingConfig({
    this.distanceFilterMeters = 20,
    this.maxAccuracyMeters = 20,
    this.maxSpeedMetersPerSecond = 150 / 3.6,
    this.stopRadiusMeters = 50,
    this.stopAfter = const Duration(minutes: 5),
    this.resumeRadiusMeters = 100,
    this.departDistanceMeters = 200,
    this.departWithin = const Duration(minutes: 1),
    this.abandonAfter = const Duration(minutes: 30),
  });

  /// 本アプリで使う設定。
  ///
  /// - 停車までの時間は、信号待ちや渋滞を停車と数えない長さとして 5 分にした
  /// - 位置の誤差の上限 20 m と速さの上限 時速 150 km は、2026-12-08 の実機の記録で、
  ///   駐車場で止まっていたのに道を走ったことになった点（誤差 27〜49 m、時速 150〜250 km 相当の飛び）を捨てられる値にした
  /// - 走り出しの「1 分で 200 m」は時速およそ 12 km。歩き（時速 4〜5 km）は走り出しとしない。
  ///   原付で遅く走る人も拾えるよう、ランニングで速く走ると走り出しとされることは受け入れた
  /// - 走り出さないまま記録をやめるまでの 30 分は、バイクまで歩いたり暖機したり、仲間を待ったりする時間より
  ///   長い値として置いた仮の値
  ///
  /// 確かめるときだけ、`--dart-define=RIDE_STOP_SECONDS=30` のように停車までの秒数を、
  /// `RIDE_DEPART_METERS` と `RIDE_DEPART_SECONDS` で走り出しの条件を、
  /// `RIDE_ABANDON_SECONDS` で記録をやめるまでの秒数を変えられる
  static const standard = RideTrackingConfig(
    stopAfter: Duration(
        seconds: int.fromEnvironment('RIDE_STOP_SECONDS', defaultValue: 300)),
    departDistanceMeters:
        int.fromEnvironment('RIDE_DEPART_METERS', defaultValue: 200) * 1.0,
    departWithin: Duration(
        seconds: int.fromEnvironment('RIDE_DEPART_SECONDS', defaultValue: 60)),
    abandonAfter: Duration(
        seconds:
            int.fromEnvironment('RIDE_ABANDON_SECONDS', defaultValue: 1800)),
  );

  Map<String, Object> toMap() => {
        'distanceFilter': distanceFilterMeters,
        'maxAccuracy': maxAccuracyMeters,
        'maxSpeed': maxSpeedMetersPerSecond,
        'stopRadius': stopRadiusMeters,
        'stopSeconds': stopAfter.inSeconds,
        'resumeRadius': resumeRadiusMeters,
        'departMeters': departDistanceMeters,
        'departSeconds': departWithin.inSeconds,
        'abandonSeconds': abandonAfter.inSeconds,
      };
}

/// 位置の取得側（iOS のネイティブコード）から届く出来事
sealed class RideTrackerEvent {
  final DateTime at;
  const RideTrackerEvent(this.at);

  static RideTrackerEvent? fromMap(Map<Object?, Object?> map) {
    final at = DateTime.fromMillisecondsSinceEpoch((map['t'] as num).toInt());
    return switch (map['type']) {
      'point' => RidePointEvent(
          at: at,
          latitude: (map['lat'] as num).toDouble(),
          longitude: (map['lng'] as num).toDouble(),
          accuracy: (map['acc'] as num).toDouble(),
          afterGap: map['gap'] == true,
        ),
      'stop' => RideStopEvent(
          at: at,
          latitude: (map['lat'] as num).toDouble(),
          longitude: (map['lng'] as num).toDouble(),
        ),
      'resume' => RideResumeEvent(at),
      'abandon' => RideAbandonEvent(at),
      _ => null,
    };
  }
}

/// 走行中に取った位置
class RidePointEvent extends RideTrackerEvent {
  final double latitude;
  final double longitude;
  final double accuracy;
  final bool afterGap;

  const RidePointEvent({
    required DateTime at,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    this.afterGap = false,
  }) : super(at);
}

/// 停車した。[at] は停車した地点に着いた日時（停車と判定した日時ではない）
class RideStopEvent extends RideTrackerEvent {
  final double latitude;
  final double longitude;

  const RideStopEvent({
    required DateTime at,
    required this.latitude,
    required this.longitude,
  }) : super(at);
}

/// 停車のあと走り出した
class RideResumeEvent extends RideTrackerEvent {
  const RideResumeEvent(super.at);
}

/// 記録を始めてから [RideTrackingConfig.abandonAfter] の間、一度も走り出さなかったので、位置の取得側が記録をやめた
class RideAbandonEvent extends RideTrackerEvent {
  const RideAbandonEvent(super.at);
}

/// 位置の取得を行うネイティブコードとのやりとり。
///
/// 位置の取得と停車の判定はネイティブ側で行う。iOS がアプリを起動し直して位置を届けるとき、
/// 画面（Flutter）が立ち上がらないまま動くことがあるため。ネイティブ側は出来事をファイルにためておき、
/// アプリは [takeEvents] で取り出して DB に移す
abstract class RideTracker {
  Future<LocationAuthorization> authorization();

  /// 「使用中のみ許可」を求める。尋ね済みなら今の許可をそのまま返す
  Future<LocationAuthorization> requestWhenInUse();

  /// 「常に許可」を求める。iOS では 1 回しか尋ねられず、2 回目以降は何も表示されない
  Future<LocationAuthorization> requestAlways();

  /// 位置の取得を始める。[afterGap] が true なら、最初の点を途切れたあとの点として記録する
  Future<void> start(RideTrackingConfig config, {bool afterGap = false});

  /// 位置の取得をやめる
  Future<void> stop();

  /// ネイティブ側が位置を取得中か
  Future<bool> isActive();

  /// ためてある出来事を古い順に取り出す。取り出した分はネイティブ側から消える
  Future<List<RideTrackerEvent>> takeEvents();

  /// 出来事がたまったときに届く
  Stream<void> get eventsAvailable;
}

/// iOS のネイティブコード（ios/Runner/RideTracker.swift）とのやりとり
class NativeRideTracker implements RideTracker {
  static const _channel = MethodChannel('moto_note/ride_tracker');
  static const _events = EventChannel('moto_note/ride_tracker/events');

  @override
  Future<LocationAuthorization> authorization() async =>
      _parse(await _channel.invokeMethod<String>('authorization'));

  @override
  Future<LocationAuthorization> requestWhenInUse() async =>
      _parse(await _channel.invokeMethod<String>('requestWhenInUse'));

  @override
  Future<LocationAuthorization> requestAlways() async =>
      _parse(await _channel.invokeMethod<String>('requestAlways'));

  @override
  Future<void> start(RideTrackingConfig config, {bool afterGap = false}) =>
      _channel.invokeMethod('start', {...config.toMap(), 'afterGap': afterGap});

  @override
  Future<void> stop() => _channel.invokeMethod('stop');

  @override
  Future<bool> isActive() async =>
      await _channel.invokeMethod<bool>('isActive') ?? false;

  @override
  Future<List<RideTrackerEvent>> takeEvents() async {
    final raw = await _channel.invokeListMethod<Object?>('takeEvents') ?? [];
    return [
      for (final e in raw)
        if (e is Map) RideTrackerEvent.fromMap(e),
    ].whereType<RideTrackerEvent>().toList();
  }

  @override
  Stream<void> get eventsAvailable => _events.receiveBroadcastStream();

  static LocationAuthorization _parse(String? value) => switch (value) {
        'always' => LocationAuthorization.always,
        'whenInUse' => LocationAuthorization.whenInUse,
        'notDetermined' => LocationAuthorization.notDetermined,
        'servicesOff' => LocationAuthorization.servicesOff,
        _ => LocationAuthorization.denied,
      };
}
