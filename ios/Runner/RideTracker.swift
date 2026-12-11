import CoreLocation
import CoreMotion
import Flutter
import UIKit
import UserNotifications

/// 移動ログの位置を取り、停車と走り出しを判定する。
///
/// 位置はファイルにためておき、アプリ（Flutter）が `takeEvents` で取り出して DB に移す。
/// 「常に許可」のとき、アプリが終了されても iOS が位置の変化でアプリを起動し直すが、
/// そのとき画面（Flutter）は立ち上がらないことがあるため、ネイティブだけで記録を続けられるようにしている。
///
/// - 走行中：GPS で距離ごとに位置を取る。同じ場所に一定時間とどまるか、利用者が歩き出したら停車とする
/// - 停車中：電池を減らさないよう精度を落として位置を取り続け、停車した地点から離れたら精度を戻し、
///   走り出した（1 分で 200m 進んだ）ことを確かめてから走行に戻す。
///   「常に許可」のときは、停車した地点のまわりの範囲から出るのも iOS に見張らせる（enterStoppedMode）
/// - 記録を始めてから一定時間、一度も走り出さなければ、記録をやめてアプリに知らせる（abandonIfNotDeparted）
final class RideTracker: NSObject, CLLocationManagerDelegate, FlutterStreamHandler {
  static let shared = RideTracker()

  private let manager = CLLocationManager()
  private let fileQueue = DispatchQueue(label: "moto_note.ride_tracker.file")
  private let defaults = UserDefaults.standard
  private var eventSink: FlutterEventSink?
  private var stopCheckTimer: Timer?
  private var abandonTimer: Timer?
  private let motion = CMMotionActivityManager()
  private var motionUpdating = false

  /// 停車中に停車した地点から離れたあとの位置。走り出したかを確かめるために、精度を戻して集める。
  /// nil なら、まだ離れていない（位置を粗く取っている）
  private var resumeCandidates: [CLLocation]?

  /// 走り出す前に記録した位置のうち、直近 [Config.departSeconds] 秒の分。走り出したかを確かめるために持つ
  private var recentPoints: [CLLocation] = []
  private var authorizationWaiters: [(String) -> Void] = []
  private var waitingForAlwaysPrompt = false
  private var alwaysPromptShown = false

  /// この起動で、まだ位置を 1 点も記録していないか。アプリが終了されたあとの最初の点に印を付けるため
  private var nextPointAfterGap = false

  private static let stopRegionId = "moto_note.ride_stop"

  private override init() {
    super.init()
    manager.delegate = self
  }

  // MARK: - 状態（アプリが終了されても残すため UserDefaults に置く）

  private enum Key {
    static let active = "rideTracker.active"
    static let stopped = "rideTracker.stopped"
    static let anchorLat = "rideTracker.anchorLat"
    static let anchorLng = "rideTracker.anchorLng"
    static let anchorTime = "rideTracker.anchorTime"
    static let lastPointTime = "rideTracker.lastPointTime"
    static let lastPointLat = "rideTracker.lastPointLat"
    static let lastPointLng = "rideTracker.lastPointLng"
    static let config = "rideTracker.config"
    static let startedAt = "rideTracker.startedAt"
    static let departed = "rideTracker.departed"
  }

  /// 記録を始めた日時
  private var startedAt: Date? {
    get {
      defaults.object(forKey: Key.startedAt) == nil
        ? nil : Date(timeIntervalSince1970: defaults.double(forKey: Key.startedAt))
    }
    set {
      if let value = newValue {
        defaults.set(value.timeIntervalSince1970, forKey: Key.startedAt)
      } else {
        defaults.removeObject(forKey: Key.startedAt)
      }
    }
  }

  /// 記録を始めてから一度でも走り出したか。アプリ（Dart）側も同じ条件で走り出しを判定しているが、
  /// アプリが立ち上がっていなくても [abandonIfNotDeparted] で記録をやめられるよう、こちらでも持つ
  private var departed: Bool {
    get { defaults.bool(forKey: Key.departed) }
    set { defaults.set(newValue, forKey: Key.departed) }
  }

  private var isActive: Bool {
    get { defaults.bool(forKey: Key.active) }
    set { defaults.set(newValue, forKey: Key.active) }
  }

  private var isStopped: Bool {
    get { defaults.bool(forKey: Key.stopped) }
    set { defaults.set(newValue, forKey: Key.stopped) }
  }

  /// 最後に動いたと判定した地点と日時。ここから一定の範囲の中に一定時間とどまったら停車とする
  private var anchor: (location: CLLocationCoordinate2D, time: Date)? {
    get {
      guard defaults.object(forKey: Key.anchorTime) != nil else { return nil }
      return (
        CLLocationCoordinate2D(
          latitude: defaults.double(forKey: Key.anchorLat),
          longitude: defaults.double(forKey: Key.anchorLng)),
        Date(timeIntervalSince1970: defaults.double(forKey: Key.anchorTime))
      )
    }
    set {
      if let value = newValue {
        defaults.set(value.location.latitude, forKey: Key.anchorLat)
        defaults.set(value.location.longitude, forKey: Key.anchorLng)
        defaults.set(value.time.timeIntervalSince1970, forKey: Key.anchorTime)
      } else {
        defaults.removeObject(forKey: Key.anchorTime)
      }
    }
  }

  /// 最後に記録した位置。次の位置がここからありえない速さで飛んでいたら、ズレとして捨てるために持つ
  private var lastPoint: CLLocation? {
    get {
      guard let time = lastPointTime, defaults.object(forKey: Key.lastPointLat) != nil else { return nil }
      return CLLocation(
        coordinate: CLLocationCoordinate2D(
          latitude: defaults.double(forKey: Key.lastPointLat),
          longitude: defaults.double(forKey: Key.lastPointLng)),
        altitude: 0, horizontalAccuracy: 0, verticalAccuracy: -1, timestamp: time)
    }
    set {
      if let value = newValue {
        defaults.set(value.coordinate.latitude, forKey: Key.lastPointLat)
        defaults.set(value.coordinate.longitude, forKey: Key.lastPointLng)
      } else {
        defaults.removeObject(forKey: Key.lastPointLat)
      }
    }
  }

  private var lastPointTime: Date? {
    get {
      defaults.object(forKey: Key.lastPointTime) == nil
        ? nil : Date(timeIntervalSince1970: defaults.double(forKey: Key.lastPointTime))
    }
    set {
      if let value = newValue {
        defaults.set(value.timeIntervalSince1970, forKey: Key.lastPointTime)
      } else {
        defaults.removeObject(forKey: Key.lastPointTime)
      }
    }
  }

  private struct Config {
    var distanceFilter: Double = 20
    var maxAccuracy: Double = 20
    var maxSpeed: Double = 150 / 3.6
    var stopRadius: Double = 50
    var stopSeconds: Double = 300
    var resumeRadius: Double = 100
    var departMeters: Double = 200
    var departSeconds: Double = 60
    var abandonSeconds: Double = 1800

    init() {}

    init(_ map: [String: Any]) {
      distanceFilter = (map["distanceFilter"] as? NSNumber)?.doubleValue ?? distanceFilter
      maxAccuracy = (map["maxAccuracy"] as? NSNumber)?.doubleValue ?? maxAccuracy
      maxSpeed = (map["maxSpeed"] as? NSNumber)?.doubleValue ?? maxSpeed
      stopRadius = (map["stopRadius"] as? NSNumber)?.doubleValue ?? stopRadius
      stopSeconds = (map["stopSeconds"] as? NSNumber)?.doubleValue ?? stopSeconds
      resumeRadius = (map["resumeRadius"] as? NSNumber)?.doubleValue ?? resumeRadius
      departMeters = (map["departMeters"] as? NSNumber)?.doubleValue ?? departMeters
      departSeconds = (map["departSeconds"] as? NSNumber)?.doubleValue ?? departSeconds
      abandonSeconds = (map["abandonSeconds"] as? NSNumber)?.doubleValue ?? abandonSeconds
    }

    var map: [String: Any] {
      [
        "distanceFilter": distanceFilter, "maxAccuracy": maxAccuracy, "maxSpeed": maxSpeed,
        "stopRadius": stopRadius, "stopSeconds": stopSeconds, "resumeRadius": resumeRadius,
        "departMeters": departMeters, "departSeconds": departSeconds,
        "abandonSeconds": abandonSeconds,
      ]
    }
  }

  private var config: Config {
    get { (defaults.dictionary(forKey: Key.config)).map(Config.init) ?? Config() }
    set { defaults.set(newValue.map, forKey: Key.config) }
  }

  // MARK: - 起動とアプリとのつなぎ

  /// アプリの起動時に呼ぶ。記録中なら位置の取得を再開する。
  /// iOS が位置の変化でアプリを起動し直したときも、ここで再開しないと位置が届かない
  func restoreOnLaunch() {
    guard isActive else { return }
    if abandonIfNotDeparted(now: Date()) { return }
    // 走行中に終了されていたなら、終了から今までに通った道は分からない
    nextPointAfterGap = !isStopped
    startServices()
  }

  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "moto_note/ride_tracker", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
    FlutterEventChannel(name: "moto_note/ride_tracker/events", binaryMessenger: messenger)
      .setStreamHandler(self)
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "authorization":
      result(authorizationName)
    case "requestWhenInUse":
      requestWhenInUse(result)
    case "requestAlways":
      requestAlways(result)
    case "start":
      let args = call.arguments as? [String: Any] ?? [:]
      start(config: Config(args), afterGap: args["afterGap"] as? Bool ?? false)
      result(nil)
    case "stop":
      stop()
      result(nil)
    case "isActive":
      result(isActive)
    case "takeEvents":
      fileQueue.async {
        let events = self.readAndClearEvents()
        DispatchQueue.main.async { result(events) }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  // MARK: - 許可

  private var authorizationName: String {
    // 端末全体の位置情報サービスがオフのときは、このアプリの許可を変えても位置を取れない。
    // 案内する設定の場所が違うため、許可されていない場合と分けて返す
    guard CLLocationManager.locationServicesEnabled() else {
      return "servicesOff"
    }
    switch manager.authorizationStatus {
    case .authorizedAlways: return "always"
    case .authorizedWhenInUse: return "whenInUse"
    case .notDetermined: return "notDetermined"
    default: return "denied"
    }
  }

  private func requestWhenInUse(_ result: @escaping FlutterResult) {
    guard manager.authorizationStatus == .notDetermined else {
      result(authorizationName)
      return
    }
    authorizationWaiters.append { result($0) }
    manager.requestWhenInUseAuthorization()
  }

  /// 「常に許可」を求める。iOS は 2 回目以降は何も表示せず、許可の変化も届かない。
  /// そのため、尋ねる画面が出た（アプリが一時的に裏に回った）かどうかで、答えを待つかを決める
  private func requestAlways(_ result: @escaping FlutterResult) {
    guard manager.authorizationStatus == .authorizedWhenInUse else {
      result(authorizationName)
      return
    }
    authorizationWaiters.append { result($0) }
    waitingForAlwaysPrompt = true
    alwaysPromptShown = false
    let center = NotificationCenter.default
    var observers: [NSObjectProtocol] = []
    observers.append(center.addObserver(
      forName: UIApplication.willResignActiveNotification, object: nil, queue: .main
    ) { [weak self] _ in self?.alwaysPromptShown = true })
    observers.append(center.addObserver(
      forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
    ) { [weak self] _ in
      observers.forEach { center.removeObserver($0) }
      self?.finishWaitingForAuthorization()
    })
    manager.requestAlwaysAuthorization()
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
      guard let self, self.waitingForAlwaysPrompt, !self.alwaysPromptShown else { return }
      observers.forEach { center.removeObserver($0) }
      self.finishWaitingForAuthorization()
    }
  }

  private func finishWaitingForAuthorization() {
    waitingForAlwaysPrompt = false
    let name = authorizationName
    let waiters = authorizationWaiters
    authorizationWaiters = []
    waiters.forEach { $0(name) }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    if manager.authorizationStatus != .notDetermined && !waitingForAlwaysPrompt {
      finishWaitingForAuthorization()
    }
    if isActive {
      // 「常に許可」に変わったら、終了されても起動し直してもらえるよう大きな移動の検知をかける
      startServices()
    }
  }

  // MARK: - 記録の開始・終了

  private func start(config: Config, afterGap: Bool) {
    self.config = config
    if !isActive {
      isStopped = false
      anchor = nil
      lastPoint = nil
      lastPointTime = nil
      startedAt = Date()
      departed = false
      recentPoints = []
      resumeCandidates = nil
    }
    isActive = true
    nextPointAfterGap = afterGap
    startServices()
  }

  private func stop() {
    isActive = false
    isStopped = false
    anchor = nil
    lastPoint = nil
    lastPointTime = nil
    startedAt = nil
    departed = false
    recentPoints = []
    resumeCandidates = nil
    stopCheckTimer?.invalidate()
    stopCheckTimer = nil
    abandonTimer?.invalidate()
    abandonTimer = nil
    stopMotionUpdates()
    manager.stopUpdatingLocation()
    manager.stopMonitoringSignificantLocationChanges()
    stopMonitoringStopRegion()
  }

  private var hasAlways: Bool { manager.authorizationStatus == .authorizedAlways }

  private func startServices() {
    guard manager.authorizationStatus == .authorizedAlways
      || manager.authorizationStatus == .authorizedWhenInUse
    else { return }
    manager.allowsBackgroundLocationUpdates = true
    manager.pausesLocationUpdatesAutomatically = false
    manager.showsBackgroundLocationIndicator = true
    manager.activityType = .automotiveNavigation
    if hasAlways {
      manager.startMonitoringSignificantLocationChanges()
    }
    startAbandonTimer()
    if isStopped {
      enterStoppedMode()
    } else {
      enterMovingMode()
    }
  }

  private func enterMovingMode() {
    stopMonitoringStopRegion()
    manager.desiredAccuracy = kCLLocationAccuracyBest
    manager.distanceFilter = config.distanceFilter
    manager.startUpdatingLocation()
    // 止まっていると位置が届かないため、停車の判定は時計でも行う
    stopCheckTimer?.invalidate()
    stopCheckTimer = Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
      self?.checkStopped(now: Date())
    }
    startMotionUpdates()
  }

  private func enterStoppedMode() {
    stopCheckTimer?.invalidate()
    stopCheckTimer = nil
    stopMotionUpdates()
    resumeCandidates = nil
    // 停車中も位置を粗く取り続け、停車した地点から離れた位置が届いた時点で走行に戻す（handle）。
    // 範囲を出たことの知らせ（didExitRegion）だけに頼ると、シミュレーターで走り出してから約 35 秒
    // 届かず、その間の経路が残らなかったため。知らせがいつ届くかは Apple の資料に記載が無い。
    // 精度を落として、停車中の電池の消費を抑える
    manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    manager.distanceFilter = config.resumeRadius / 2
    manager.startUpdatingLocation()
    // iOS がアプリを終了させた場合でも、範囲を出たときに起動し直してもらうために残す
    if hasAlways, let anchor {
      let region = CLCircularRegion(
        center: anchor.location, radius: config.resumeRadius, identifier: Self.stopRegionId)
      region.notifyOnExit = true
      region.notifyOnEntry = false
      manager.startMonitoring(for: region)
    }
  }

  private func stopMonitoringStopRegion() {
    for region in manager.monitoredRegions where region.identifier == Self.stopRegionId {
      manager.stopMonitoring(for: region)
    }
  }

  // MARK: - 位置の受け取り

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard isActive else { return }
    for location in locations {
      handle(location)
    }
  }

  private func handle(_ location: CLLocation) {
    // 古い位置（iOS が最後に取った位置を最初に届けることがある）は使わない
    if let last = lastPointTime, location.timestamp <= last { return }
    guard location.horizontalAccuracy >= 0 else { return }

    if abandonIfNotDeparted(now: location.timestamp) { return }

    if isStopped {
      handleWhileStopped(location)
      return
    }

    guard location.horizontalAccuracy <= config.maxAccuracy else { return }
    if let last = lastPoint {
      let seconds = location.timestamp.timeIntervalSince(last.timestamp)
      if seconds > 0, location.distance(from: last) / seconds > config.maxSpeed { return }
    }
    closeGapAsStop(before: location)
    record(location)
    if !departed {
      recentPoints.append(location)
      recentPoints.removeAll {
        location.timestamp.timeIntervalSince($0.timestamp) > config.departSeconds
      }
      if departureStart(in: recentPoints) != nil {
        departed = true
        recentPoints = []
      }
    }
    checkStopped(now: location.timestamp)
  }

  /// 停車中に届いた位置を扱う。
  ///
  /// 停車した地点から [Config.resumeRadius] 離れるまでは、粗い位置で離れたかだけを見る。
  /// 離れたら精度を走行中と同じに戻し、走り出した（[departureStart]）ことを確かめてから走行に戻す。
  /// 停車中にバイクを降りて歩いた（休憩や観光）分を、走行の経路・距離・時間に入れないため。
  /// 走り出すまでに集めた位置は記録せず、走り出した点から記録する
  private func handleWhileStopped(_ location: CLLocation) {
    guard let anchor else { return }
    let anchorLocation = CLLocation(
      latitude: anchor.location.latitude, longitude: anchor.location.longitude)

    guard var candidates = resumeCandidates else {
      guard location.horizontalAccuracy <= config.resumeRadius,
        location.distance(from: anchorLocation) > config.resumeRadius
      else { return }
      startConfirmingResume()
      if location.horizontalAccuracy <= config.maxAccuracy {
        resumeCandidates = [location]
      }
      return
    }

    guard location.horizontalAccuracy <= config.maxAccuracy else { return }
    if let last = candidates.last {
      let seconds = location.timestamp.timeIntervalSince(last.timestamp)
      if seconds > 0, location.distance(from: last) / seconds > config.maxSpeed { return }
    }
    candidates.append(location)
    candidates.removeAll {
      location.timestamp.timeIntervalSince($0.timestamp) > config.departSeconds
    }
    resumeCandidates = candidates

    if let start = departureStart(in: candidates) {
      let moved = candidates.drop { $0.timestamp < start.timestamp }
      resume(at: start.timestamp)
      departed = true
      for point in moved {
        record(point)
      }
      return
    }

    // 歩いてバイクのところへ戻ってきたら、また粗く取って電池を抑える
    if location.distance(from: anchorLocation) <= config.resumeRadius {
      enterStoppedMode()
    }
  }

  /// 停車した地点から離れたので、走り出したかを確かめられるよう、精度を走行中と同じに戻す
  private func startConfirmingResume() {
    resumeCandidates = []
    manager.desiredAccuracy = kCLLocationAccuracyBest
    manager.distanceFilter = config.distanceFilter
    manager.startUpdatingLocation()
  }

  /// [points]（古い順、直近 [Config.departSeconds] 秒の分）の最後の点から、直線で [Config.departMeters]
  /// 以上離れた最も古い点を返す。あれば、その点から走り出したとする（時速およそ 12km。歩きは含まない）。
  ///
  /// アプリ（Dart）側の RideLogRepository._findDeparture と同じ条件。直線で測るのは、止まっている間の
  /// 位置のズレは行ったり来たりするので、道のりで測ると止まっていても走り出したことになるため
  private func departureStart(in points: [CLLocation]) -> CLLocation? {
    guard let latest = points.last else { return nil }
    return points.first { latest.distance(from: $0) >= config.departMeters }
  }

  /// 最後に動いた時刻から [Config.stopSeconds] 以上たって、停車の範囲の外で次の位置が届いたら、
  /// その間を停車として記録する。
  ///
  /// 停車の判定は時計（stopCheckTimer）でも行うが、iOS がアプリを一時停止させると時計も止まる。
  /// そのまま次の位置が離れた場所で届くと、止まっていた時間が走行時間に入ってしまうため
  /// （2026-12-08 の実機の記録で、記録の開始から約 2 時間止まっていた分が走行時間に入った）
  private func closeGapAsStop(before location: CLLocation) {
    guard let anchor,
      location.timestamp.timeIntervalSince(anchor.time) >= config.stopSeconds
    else { return }
    let distance = location.distance(
      from: CLLocation(latitude: anchor.location.latitude, longitude: anchor.location.longitude))
    // 範囲の中なら、このあとの checkStopped が停車にする
    guard distance > config.stopRadius else { return }
    append([
      "type": "stop",
      "t": Int64(anchor.time.timeIntervalSince1970 * 1000),
      "lat": anchor.location.latitude,
      "lng": anchor.location.longitude,
    ])
    append(["type": "resume", "t": Int64(location.timestamp.timeIntervalSince1970 * 1000)])
    self.anchor = nil
  }

  private func record(_ location: CLLocation) {
    lastPointTime = location.timestamp
    lastPoint = location
    append([
      "type": "point",
      "t": Int64(location.timestamp.timeIntervalSince1970 * 1000),
      "lat": location.coordinate.latitude,
      "lng": location.coordinate.longitude,
      "acc": location.horizontalAccuracy,
      "gap": nextPointAfterGap,
    ])
    nextPointAfterGap = false

    if let anchor {
      let distance = location.distance(
        from: CLLocation(latitude: anchor.location.latitude, longitude: anchor.location.longitude))
      if distance <= config.stopRadius { return }
    }
    anchor = (location.coordinate, location.timestamp)
  }

  /// 最後に動いた地点のまわりに一定時間とどまっていれば停車とする。
  /// [walking] が true（利用者が歩き出した）なら、時間を待たずに停車とする
  private func checkStopped(now: Date, walking: Bool = false) {
    guard isActive, !isStopped, let anchor else { return }
    guard walking || now.timeIntervalSince(anchor.time) >= config.stopSeconds else { return }
    isStopped = true
    append([
      "type": "stop",
      "t": Int64(anchor.time.timeIntervalSince1970 * 1000),
      "lat": anchor.location.latitude,
      "lng": anchor.location.longitude,
    ])
    enterStoppedMode()
  }

  private func resume(at time: Date) {
    guard isStopped else { return }
    isStopped = false
    anchor = nil
    resumeCandidates = nil
    append(["type": "resume", "t": Int64(time.timeIntervalSince1970 * 1000)])
    enterMovingMode()
  }

  // MARK: - 歩き出しの検知

  /// 走行中、iOS の動きの判定（Core Motion）で利用者が歩き出したと分かったら、5 分を待たずに停車とする。
  ///
  /// 信号待ちでは利用者はバイクに乗ったままで、立ち寄りではバイクを降りて歩く。
  /// 時間（5 分）だけでは両者を見分けられず、立ち寄りの間が走行時間に入るため。
  /// スマホをバイクのホルダーに付けたままなら歩きは検知されず、これまでどおり時間で判定する。
  /// 「モーションとフィットネス」が許可されていなければ何も届かず、同じく時間だけで判定する
  private func startMotionUpdates() {
    guard CMMotionActivityManager.isActivityAvailable(), !motionUpdating else { return }
    motionUpdating = true
    motion.startActivityUpdates(to: .main) { [weak self] activity in
      guard let self, let activity, activity.walking, activity.confidence != .low else { return }
      self.checkStopped(now: Date(), walking: true)
    }
  }

  private func stopMotionUpdates() {
    guard motionUpdating else { return }
    motionUpdating = false
    motion.stopActivityUpdates()
  }

  // MARK: - 走り出さないままの記録の取りやめ

  private func startAbandonTimer() {
    abandonTimer?.invalidate()
    abandonTimer = nil
    guard !departed else { return }
    abandonTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
      _ = self?.abandonIfNotDeparted(now: Date())
    }
  }

  /// 記録を始めてから [Config.abandonSeconds] 秒たっても一度も走り出していなければ、記録をやめ、
  /// アプリに "abandon" を届けて、利用者に通知で知らせる。やめたら true を返す。
  ///
  /// 「記録を始める」を押したまま忘れたり、押し間違えたりしたときに、位置を取り続けて電池を減らさないため。
  /// 記録の中身（走り出す前の位置）はアプリ側で捨てる
  @discardableResult
  private func abandonIfNotDeparted(now: Date) -> Bool {
    guard isActive, !departed, let startedAt,
      now.timeIntervalSince(startedAt) >= config.abandonSeconds
    else { return false }
    stop()
    append(["type": "abandon", "t": Int64(now.timeIntervalSince1970 * 1000)])
    let content = UNMutableNotificationContent()
    content.title = "移動ログの記録をやめました"
    content.body = "記録を始めてから \(Int(config.abandonSeconds / 60)) 分、走り出さなかったため、記録をやめて残さないことにしました"
    UNUserNotificationCenter.current().add(
      UNNotificationRequest(identifier: "moto_note.ride_abandoned", content: content, trigger: nil))
    return true
  }

  func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
    guard isActive, isStopped, region.identifier == Self.stopRegionId else { return }
    // 範囲を出ただけでは、歩いて離れたのかバイクで走り出したのか分からないので、精度を戻して確かめる
    if resumeCandidates == nil {
      startConfirmingResume()
    }
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    NSLog("移動ログの位置の取得に失敗しました: \(error)")
  }

  // MARK: - 出来事のファイル

  private var eventsFileURL: URL? {
    guard let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
    else { return nil }
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    return dir.appendingPathComponent("ride_events.jsonl")
  }

  private func append(_ event: [String: Any]) {
    fileQueue.async {
      guard let url = self.eventsFileURL,
        var data = try? JSONSerialization.data(withJSONObject: event)
      else { return }
      data.append(0x0A)
      if let handle = try? FileHandle(forWritingTo: url) {
        handle.seekToEndOfFile()
        handle.write(data)
        try? handle.close()
      } else {
        try? data.write(to: url)
      }
      DispatchQueue.main.async { self.eventSink?(nil) }
    }
  }

  /// fileQueue の上で呼ぶ
  private func readAndClearEvents() -> [[String: Any]] {
    guard let url = eventsFileURL, let data = try? Data(contentsOf: url) else { return [] }
    try? FileManager.default.removeItem(at: url)
    return data.split(separator: 0x0A).compactMap {
      try? JSONSerialization.jsonObject(with: Data($0)) as? [String: Any]
    }
  }
}
