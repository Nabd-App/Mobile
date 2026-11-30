import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../features/emergency/emergency_screen.dart';
import 'notification_service.dart';
import 'profile_store.dart';

/// هز الجوال ← شاشة الطوارئ.
/// بنحسب الهزة القوية (تسارع أكتر من 16 م/ث² بعد ما نشيل الجاذبية)،
/// ولازم 3 هزات خلال ثانية ونص، عشان المشي أو الركوب ما يفتحها بالغلط.
/// بيشتغل والتطبيق مفتوح (حتى لو الشاشة على أي صفحة جوا التطبيق).
class ShakeService with WidgetsBindingObserver {
  ShakeService._();
  static final instance = ShakeService._();

  static const _threshold = 16.0; // م/ث²
  static const _needed = 3;
  static const _window = Duration(milliseconds: 1500);
  static const _cooldown = Duration(seconds: 4);

  StreamSubscription<UserAccelerometerEvent>? _sub;
  final _hits = <DateTime>[];
  DateTime _lastHit = DateTime(2000);
  DateTime _lastTrigger = DateTime(2000);
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    ProfileStore.instance.addListener(_sync);
    _sync();
  }

  void _sync() => ProfileStore.instance.shakeOn ? _listen() : _stop();

  void _listen() {
    if (_sub != null) return;
    try {
      _sub = userAccelerometerEventStream(samplingPeriod: SensorInterval.gameInterval).listen(
        _onEvent,
        onError: (_) => _stop(), // جوال ما فيه حسّاس
        cancelOnError: true,
      );
    } catch (_) {
      _sub = null;
    }
  }

  void _stop() {
    _sub?.cancel();
    _sub = null;
    _hits.clear();
  }

  void _onEvent(UserAccelerometerEvent e) {
    final g = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
    if (g < _threshold) return;
    final now = DateTime.now();
    // نفس الهزة بتعطي كذا قراءة ورا بعض: بنعدّها مرة وحدة
    if (now.difference(_lastHit) < const Duration(milliseconds: 250)) return;
    _lastHit = now;
    _hits
      ..add(now)
      ..removeWhere((t) => now.difference(t) > _window);
    if (_hits.length < _needed) return;
    _hits.clear();
    if (now.difference(_lastTrigger) < _cooldown) return;
    _lastTrigger = now;
    final nav = NotificationService.navigatorKey.currentState;
    if (nav != null && !EmergencyScreen.isOpen) EmergencyScreen.open(nav, fromShake: true);
  }

  // بنوقف الحسّاس لما التطبيق يروح للخلفية، عشان البطارية
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _sync();
      NotificationService.instance.touch();
    } else if (state == AppLifecycleState.paused) {
      _stop();
    }
  }
}
