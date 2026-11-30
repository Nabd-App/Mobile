import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/auth_scaffold.dart';
import '../../core/widgets/primary_button.dart';

/// إدخال رمز التحقق المكوّن من 4 أرقام
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const _length = 4;
  static const _seconds = 30;

  final _controllers = List.generate(_length, (_) => TextEditingController());
  final _nodes = List.generate(_length, (_) => FocusNode());
  Timer? _timer;
  int _left = _seconds;
  bool _resentOnce = false;
  bool _loading = false;
  String? _error;

  String get _code => _controllers.map((c) => c.text).join();

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _left = _seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left <= 1) t.cancel();
      if (mounted) setState(() => _left = _left > 0 ? _left - 1 : 0);
    });
  }

  void _onChanged(int i, String v) {
    if (v.length > 1) {
      // لصق الرمز كامل مرة وحدة
      final digits = v.replaceAll(RegExp(r'\D'), '');
      for (var k = 0; k < _length; k++) {
        _controllers[k].text = k < digits.length ? digits[k] : '';
      }
      final last = digits.isEmpty ? 0 : (digits.length > _length ? _length : digits.length) - 1;
      _nodes[last].requestFocus();
    } else if (v.isNotEmpty && i < _length - 1) {
      _nodes[i + 1].requestFocus();
    } else if (v.isEmpty && i > 0) {
      _nodes[i - 1].requestFocus();
    }
    setState(() => _error = null);
  }

  Future<void> _resend() async {
    final email = ModalRoute.of(context)?.settings.arguments as String?;
    setState(() => _resentOnce = true);
    await AuthService.instance.sendResetCode(email ?? '');
    if (!mounted) return;
    for (final c in _controllers) {
      c.clear();
    }
    _nodes.first.requestFocus();
    setState(_startTimer);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أرسلنا رمزًا جديدًا إلى بريدكِ')));
  }

  Future<void> _verify() async {
    if (_code.length < _length) {
      setState(() => _error = 'أدخلي الرمز كاملاً');
      return;
    }
    setState(() => _loading = true);
    final ok = await AuthService.instance.verifyCode(_code);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.of(context).pushReplacementNamed(Routes.newPassword);
    } else {
      setState(() => _error = 'الرمز غير صحيح، حاولي مرة أخرى');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_left ~/ 60).toString().padLeft(2, '0');
    final ss = (_left % 60).toString().padLeft(2, '0');
    return AuthScaffold(
      title: 'رمز التحقق',
      children: [
        const Align(alignment: AlignmentDirectional.centerStart, child: IconBadge(icon: Icons.lock_outline)),
        const SizedBox(height: 20),
        const AuthHeading(
          title: 'تم إرسال رمز التحقق',
          subtitle: 'أدخلي الرمز الذي تم إرساله إلى بريدكِ الإلكتروني',
        ),
        const SizedBox(height: 28),
        // الأرقام بتنكتب من اليسار لليمين حتى بالعربي
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_length, (i) {
              return Container(
                width: 66,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                child: TextField(
                  controller: _controllers[i],
                  focusNode: _nodes[i],
                  autofocus: i == 0,
                  textAlign: TextAlign.center,
                  textAlignVertical: TextAlignVertical.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(fontSize: 32, color: AppColors.roseDigit, fontWeight: FontWeight.w500),
                  onChanged: (v) => _onChanged(i, v),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '_',
                    hintStyle: const TextStyle(color: AppColors.roseDigit),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: _error != null ? AppColors.error : AppColors.fieldBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.rose),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.error, fontSize: 13)),
        ],
        const SizedBox(height: 18),
        Text('الوقت المتبقي $mm:$ss',
            textAlign: TextAlign.center, style: const TextStyle(color: AppColors.rose, fontSize: 16)),
        const SizedBox(height: 4),
        Center(
          child: TextButton(
            onPressed: (_left == 0 && !_resentOnce) ? _resend : null,
            child: Text(
              _resentOnce ? 'تم إعادة الإرسال' : 'أعد إرسال رمز التحقق لمرة واحدة',
              style: TextStyle(
                fontSize: 11,
                color: (_left == 0 && !_resentOnce) ? AppColors.peachText : AppColors.peachText.withAlpha(140),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        PrimaryButton(label: 'إرسال رابط الاستعادة', loading: _loading, onPressed: _verify),
      ],
    );
  }
}
