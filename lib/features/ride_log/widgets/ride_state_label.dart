import 'package:flutter/material.dart';
import '../../../models/ride_log.dart';

/// 記録中の移動ログの状態を表す言葉とアイコン。記録中の画面とホームの帯で同じものを出す
({String label, IconData icon}) rideStateLabel(RideLog ride) {
  if (ride.isWaitingToDepart) {
    return (label: '出発準備中', icon: Icons.hourglass_empty);
  }
  if (ride.status == RideStatus.stopped) {
    return (label: '停車中', icon: Icons.local_parking);
  }
  return (label: '走行中', icon: Icons.two_wheeler);
}
