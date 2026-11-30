import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// جسر الصوت بين رفق (صفحة الويب) والفلاتر.
/// رفق بيبعت أوامر عبر قناة NabdVoice: listen / stopListen / speak / stopSpeak،
/// والفلاتر بيرد بالنتائج عبر دوال JavaScript: nabdVoiceResult / nabdVoiceEnd / nabdTtsDone.
class RafqVoiceBridge {
  RafqVoiceBridge(this._web);

  final WebViewController _web;
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _sttReady = false;
  bool _listening = false; // في جلسة استماع مفتوحة لازم نسكّرها بـ nabdVoiceEnd
  String? _arLocale;

  static const channelName = 'NabdVoice';

  /// نسجّل القناة قبل تحميل الصفحة
  Future<void> attach() async {
    await _web.addJavaScriptChannel(channelName, onMessageReceived: (m) => _onMessage(m.message));
    await _setupTts();
  }

  Future<void> dispose() async {
    try {
      await _stt.cancel();
      await _tts.stop();
    } catch (_) {}
  }

  // ---------------- الأوامر من رفق ----------------
  Future<void> _onMessage(String raw) async {
    Map<String, dynamic> msg;
    try {
      msg = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    switch (msg['cmd']) {
      case 'listen':
        await _listen();
        break;
      case 'stopListen':
        await _stt.stop(); // النتيجة النهائية بتوصل، وبعدها onStatus بيسكّر الجلسة
        break;
      case 'speak':
        final text = (msg['text'] ?? '').toString();
        if (text.isEmpty) {
          await _js('nabdTtsDone()');
        } else {
          await _tts.speak(text);
        }
        break;
      case 'stopSpeak':
        await _tts.stop();
        break;
    }
  }

  // ---------------- الاستماع ----------------
  Future<void> _listen() async {
    if (!_sttReady) {
      _sttReady = await _stt.initialize(onStatus: _onStatus, onError: _onError);
      if (!_sttReady) {
        // ما في إذن مايك أو ما في محرك تعرّف على الكلام بالجهاز
        await _js('nabdVoiceEnd("not-allowed")');
        return;
      }
      _arLocale = await _pickArabicLocale();
    }
    await _tts.stop(); // إذا رفق عم يحكي، بيسكت لما هي تحكي
    _listening = true;
    await _stt.listen(
      onResult: _onResult,
      localeId: _arLocale,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      listenOptions: SpeechListenOptions(partialResults: true, cancelOnError: true),
    );
  }

  Future<String?> _pickArabicLocale() async {
    try {
      final all = await _stt.locales();
      String? find(String prefix) {
        for (final l in all) {
          final id = l.localeId.replaceAll('-', '_').toLowerCase();
          if (id.startsWith(prefix)) return l.localeId;
        }
        return null;
      }

      return find('ar_ps') ?? find('ar_jo') ?? find('ar_eg') ?? find('ar_sa') ?? find('ar');
    } catch (_) {
      return null;
    }
  }

  void _onResult(SpeechRecognitionResult r) {
    _js('nabdVoiceResult(${jsonEncode(r.recognizedWords)}, ${r.finalResult})');
  }

  void _onStatus(String status) {
    if ((status == 'done' || status == 'notListening') && _listening) {
      _listening = false;
      _js('nabdVoiceEnd(null)');
    }
  }

  void _onError(SpeechRecognitionError e) {
    if (!_listening) return;
    _listening = false;
    final code = switch (e.errorMsg) {
      'error_no_match' || 'error_speech_timeout' => 'no-speech',
      'error_network' || 'error_network_timeout' || 'error_server' => 'network',
      'error_permission' || 'error_insufficient_permissions' => 'not-allowed',
      _ => 'aborted',
    };
    _js('nabdVoiceEnd(${jsonEncode(code)})');
  }

  // ---------------- الكلام ----------------
  Future<void> _setupTts() async {
    try {
      await _tts.setLanguage('ar');
      await _tts.setSpeechRate(Platform.isIOS ? 0.48 : 0.5);
      if (Platform.isAndroid) await _tts.setQueueMode(1); // الجمل ورا بعض بدل ما توقف بعض
    } catch (_) {}
    _tts.setCompletionHandler(() => _js('nabdTtsDone()'));
    _tts.setCancelHandler(() => _js('nabdTtsDone()'));
    _tts.setErrorHandler((_) => _js('nabdTtsDone()'));
  }

  Future<void> _js(String code) async {
    try {
      await _web.runJavaScript('try{ $code }catch(e){}');
    } catch (_) {}
  }
}
