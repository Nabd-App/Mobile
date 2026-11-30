import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'dart:convert';

import '../../core/services/profile_store.dart';
import '../setup/appointment_screen.dart';
import '../tools/psych_support_screen.dart';
import '../../core/theme/app_colors.dart';
import 'rafq_voice_bridge.dart';

/// رفق داخل التطبيق.
/// بيفتح نسخة رفق المحفوظة جوا التطبيق (assets/rafq/rafq.html)، فالردود الأساسية
/// وبطاقة الطوارئ بتشتغل بدون نت، والنسخة الذكية والبحث بيشتغلوا لما يكون في نت.
/// المايك وقراءة الردود بصوت بيشتغلوا من الفلاتر عبر RafqVoiceBridge.
class RafqScreen extends StatefulWidget {
  const RafqScreen({super.key, this.onboarding = false, this.start});

  /// true: رفق بيسأل عن معلومات الحمل أول مرة وبيرجّعها للتطبيق
  final bool onboarding;

  /// بداية خاصة للمحادثة: 'checkin' (إشعار "وينك؟")، 'mood' (فحص المزاج)، أو 'node:<id>' لموضوع معيّن
  final String? start;

  static Future<void> open(BuildContext context, {bool onboarding = false, String? start}) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => RafqScreen(onboarding: onboarding, start: start)));

  @override
  State<RafqScreen> createState() => _RafqScreenState();
}

class _RafqScreenState extends State<RafqScreen> {
  late final WebViewController _controller;
  late final RafqVoiceBridge _voice;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController(
      // المايك بيشتغل من الفلاتر (RafqVoiceBridge)، فما بنعطي الصفحة نفسها إذن مباشر
      onPermissionRequest: (request) => request.deny(),
    )
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) {
          _syncWeek();
          if (widget.onboarding) {
            _controller.runJavaScript('try{ startOnboarding(); }catch(e){}');
          } else if (widget.start == 'checkin') {
            _controller.runJavaScript('try{ startCheckin(); }catch(e){}');
          } else if (widget.start == 'mood') {
            _controller.runJavaScript('try{ startMood(); }catch(e){}');
          } else if (widget.start != null && widget.start!.startsWith('node:')) {
            // فتح رفق على موضوع معيّن (مثلاً node:recipes أو node:breast_aw)
            final id = widget.start!.substring(5).replaceAll(RegExp(r'[^a-z_]'), '');
            _controller.runJavaScript('try{ startNode("$id"); }catch(e){}');
          }
          if (mounted) setState(() => _loading = false);
        },
        // أي رابط خارجي (روابط المساعدات، المصادر، الاتصال) بيفتح برّا
        onNavigationRequest: (req) {
          final uri = Uri.tryParse(req.url);
          if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https' || uri.scheme == 'tel' || uri.scheme == 'sms')) {
            launchUrl(uri, mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ));
    // المايك والصوت من الفلاتر: لازم القناة تنسجّل قبل ما الصفحة تفتح
    _voice = RafqVoiceBridge(_controller);
    // رفق بيرجّع معلومات الحمل بعد ما الحامل تأكدها
    _controller.addJavaScriptChannel('NabdProfile', onMessageReceived: (m) => _onProfile(m.message));
    _voice.attach().whenComplete(() => _controller.loadFlutterAsset('assets/rafq/rafq.html'));
  }

  @override
  void dispose() {
    _voice.dispose();
    super.dispose();
  }

  Future<void> _onProfile(String raw) async {
    try {
      final msg = jsonDecode(raw) as Map<String, dynamic>;
      // رفق بيطلب فتح شاشة من التطبيق (حجز جلسة دعم نفسي)
      if (msg['cmd'] == 'open' && msg['screen'] == 'psych') {
        if (mounted) PsychSupportScreen.open(context);
        return;
      }
      if (msg['cmd'] != 'profile') return;
      final lmp = DateTime.tryParse((msg['lmp'] ?? '').toString());
      if (lmp != null) await ProfileStore.instance.setLmp(lmp);
    } catch (_) {
      return;
    }
    if (!mounted || !widget.onboarding) return;
    // الخطوة الجاية بالإعداد: موعد المتابعة
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AppointmentScreen()));
  }

  /// بنبعت أسبوع الحمل من التطبيق لرفق عشان يجاوب حسب مرحلتها
  Future<void> _syncWeek() async {
    final w = ProfileStore.instance.week;
    if (w == null) return;
    try {
      await _controller.runJavaScript(
          'try{ week = $w; store.set("week", $w); if (typeof setWeekLabel === "function") setWeekLabel(); }catch(e){}');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('رفق', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: SafeArea(
        top: false,
        child: Stack(children: [
          WebViewWidget(controller: _controller),
          if (_loading) const Center(child: CircularProgressIndicator(color: AppColors.rose)),
        ]),
      ),
    );
  }
}
