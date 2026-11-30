import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/pregnancy_calc.dart';

/// ملف الحمل: محفوظ على الجوال بس.
/// بنحفظ تاريخ أول يوم بآخر دورة، والأسبوع بينحسب كل يوم لحاله.
class ProfileStore extends ChangeNotifier {
  ProfileStore._();
  static final instance = ProfileStore._();

  static const _kLmp = 'nabd_lmp';
  static const _kAppt = 'nabd_next_appt';
  static const _kSetup = 'nabd_setup_done';
  static const _kEmName = 'nabd_em_name';
  static const _kEmPhone = 'nabd_em_phone';
  static const _kShake = 'nabd_shake_sos';
  static const _kGov = 'nabd_area_gov';
  static const _kLoc = 'nabd_area_loc';
  static const _kDisplaced = 'nabd_displaced';

  DateTime? lmp;
  DateTime? nextAppointment;
  bool setupDone = false;

  /// شخص قريب للطوارئ (اسم ورقم)
  String? emergencyName;
  String? emergencyPhone;

  /// هز الجوال بيفتح شاشة الطوارئ
  bool shakeOn = true;

  /// وين ساكنة هلّق (المحافظة + المنطقة). إذا نازحة: المكان اللي هي فيه هلّق.
  /// بيوصل للخادم كرقم مجمّع بس، عشان المؤسسات تعرف وين الاحتياج.
  String? governorateId;
  String? locality;

  /// نازحة عن بيتها؟ (null = ما جاوبت)
  bool? displaced;

  bool get hasArea => governorateId != null;
  bool _loaded = false;

  PregnancyCalc? get calc => lmp == null ? null : PregnancyCalc(lmp!);

  /// أسبوع الحمل الحالي (null إذا مش معروف)
  int? get week {
    final c = calc;
    if (c == null) return null;
    return c.week.clamp(4, 42).toInt();
  }

  Future<void> load() async {
    if (_loaded) return;
    final p = await SharedPreferences.getInstance();
    final l = p.getString(_kLmp);
    lmp = l == null ? null : DateTime.tryParse(l);
    final a = p.getString(_kAppt);
    nextAppointment = a == null ? null : DateTime.tryParse(a);
    setupDone = p.getBool(_kSetup) ?? false;
    emergencyName = p.getString(_kEmName);
    emergencyPhone = p.getString(_kEmPhone);
    shakeOn = p.getBool(_kShake) ?? true;
    governorateId = p.getString(_kGov);
    locality = p.getString(_kLoc);
    displaced = p.getBool(_kDisplaced);
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLmp(DateTime? d) async {
    lmp = d == null ? null : PregnancyCalc.day(d);
    final p = await SharedPreferences.getInstance();
    if (lmp == null) {
      await p.remove(_kLmp);
    } else {
      await p.setString(_kLmp, lmp!.toIso8601String());
    }
    notifyListeners();
  }

  /// لما تعرف الأسبوع من القابلة أو السونار
  Future<void> setWeek(int? w, [int days = 0]) =>
      setLmp(w == null ? null : PregnancyCalc.fromWeek(w, days));

  Future<void> setNextAppointment(DateTime? d) async {
    nextAppointment = d;
    final p = await SharedPreferences.getInstance();
    if (d == null) {
      await p.remove(_kAppt);
    } else {
      await p.setString(_kAppt, d.toIso8601String());
    }
    notifyListeners();
  }

  Future<void> markSetupDone() async {
    setupDone = true;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kSetup, true);
    notifyListeners();
  }

  Future<void> setEmergencyContact(String? name, String? phone) async {
    emergencyName = (name ?? '').trim().isEmpty ? null : name!.trim();
    emergencyPhone = (phone ?? '').trim().isEmpty ? null : phone!.replaceAll(RegExp(r'[^0-9+]'), '');
    final p = await SharedPreferences.getInstance();
    emergencyName == null ? await p.remove(_kEmName) : await p.setString(_kEmName, emergencyName!);
    emergencyPhone == null ? await p.remove(_kEmPhone) : await p.setString(_kEmPhone, emergencyPhone!);
    notifyListeners();
  }

  Future<void> setShakeOn(bool v) async {
    shakeOn = v;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kShake, v);
    notifyListeners();
  }

  Future<void> setArea({required String governorateId, String? locality, bool? displaced}) async {
    this.governorateId = governorateId;
    this.locality = locality;
    this.displaced = displaced;
    final p = await SharedPreferences.getInstance();
    await p.setString(_kGov, governorateId);
    locality == null ? await p.remove(_kLoc) : await p.setString(_kLoc, locality);
    displaced == null ? await p.remove(_kDisplaced) : await p.setBool(_kDisplaced, displaced);
    notifyListeners();
  }
}
