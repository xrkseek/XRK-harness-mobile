// Host WebView mic for LocalHostShell Face only.
// Capture API is still @xrkseek/exec-voice/capture; this shell patches
// getUserMedia/MediaRecorder onto WavRecorder (xrk/voice). Desktop and
// plain browsers keep real DOM capture — do not inject this bridge there.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../ui/chat/voice/voice_bridge.dart';

/// JS channel name — must match [hostNativeVoiceCaptureBridgeJs] + addJavaScriptChannel.
const hostVoiceCaptureChannel = 'XrkVoiceCapture';

/// Grant microphone for any leftover Chromium getUserMedia; deny camera-only.
Future<void> handleHostWebViewPermission({
  required WebViewPermissionRequest request,
  VoiceBridge? voice,
}) async {
  final needsMic = request.types.contains(WebViewPermissionResourceType.microphone);
  final needsCamera = request.types.contains(WebViewPermissionResourceType.camera);
  if (!needsMic) {
    await request.deny();
    return;
  }
  final bridge = voice ?? MethodChannelVoiceBridge();
  try {
    final permission = await bridge.requestPermission();
    if (permission == VoicePermission.blocked) {
      await bridge.openSettings();
      await request.deny();
      return;
    }
    if (permission != VoicePermission.granted) {
      await request.deny();
      return;
    }
    await request.grant();
  } on MissingPluginException {
    await request.deny();
  } on PlatformException {
    await request.deny();
  }
}

/// Injected on Face page-finished. Idempotent.
const hostNativeVoiceCaptureBridgeJs = r'''
(function () {
  if (window.__xrkNativeVoiceCapture) return;
  if (typeof XrkVoiceCapture === 'undefined' || !XrkVoiceCapture || typeof XrkVoiceCapture.postMessage !== 'function') {
    return;
  }

  var active = null;
  var pendingStop = null;
  var pendingStart = null;

  function post(op, extra) {
    var msg = Object.assign({ op: op }, extra || {});
    XrkVoiceCapture.postMessage(JSON.stringify(msg));
  }

  function b64ToBlob(b64, mime) {
    var bin = atob(b64);
    var bytes = new Uint8Array(bin.length);
    for (var i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
    return new Blob([bytes], { type: mime || 'audio/wav' });
  }

  window.__xrkVoiceCaptureOnStarted = function (ok, err) {
    var p = pendingStart;
    pendingStart = null;
    if (!p) return;
    if (ok) p.resolve();
    else p.reject(new Error(err || 'Could not start audio source'));
  };

  window.__xrkVoiceCaptureOnStopped = function (b64, err) {
    var rec = active;
    var p = pendingStop;
    pendingStop = null;
    active = null;
    if (rec) rec.state = 'inactive';
    if (p) {
      if (err) p.reject(new Error(err));
      else p.resolve(b64 || '');
    }
    if (!rec || err) return;
    var blob = b64ToBlob(b64 || '', 'audio/wav');
    var listeners = rec._listeners.dataavailable || [];
    for (var i = 0; i < listeners.length; i++) {
      try { listeners[i]({ data: blob }); } catch (e) {}
    }
    var stops = rec._listeners.stop || [];
    for (var j = 0; j < stops.length; j++) {
      try { stops[j]({}); } catch (e) {}
    }
  };

  window.__xrkVoiceCaptureOnCancel = function () {
    var rec = active;
    pendingStop = null;
    pendingStart = null;
    active = null;
    if (rec) rec.state = 'inactive';
  };

  function NativeMediaRecorder(stream) {
    this.state = 'inactive';
    this.mimeType = 'audio/wav';
    this._listeners = {};
    this._stream = stream;
  }
  NativeMediaRecorder.prototype.addEventListener = function (type, listener) {
    (this._listeners[type] || (this._listeners[type] = [])).push(listener);
  };
  NativeMediaRecorder.prototype.start = function () {
    var self = this;
    if (self.state !== 'inactive') return;
    // Mic already opened in getUserMedia (native WavRecorder).
    self.state = 'recording';
    active = self;
  };
  NativeMediaRecorder.prototype.stop = function () {
    var self = this;
    if (self.state !== 'recording') return;
    if (pendingStop) return;
    pendingStop = {
      resolve: function () {},
      reject: function () {},
    };
    // Host capture awaits dataavailable+stop; fire via __xrkVoiceCaptureOnStopped.
    post('stop');
  };

  var fakeTrack = {
    label: 'XRK Native Microphone',
    // no-op: capture ends via MediaRecorder.stop (VoiceCapture.stop/cancel).
    // Calling cancel here would race a successful stop's track.release().
    stop: function () {},
    kind: 'audio',
  };
  var fakeStream = {
    getTracks: function () { return [fakeTrack]; },
    getAudioTracks: function () { return [fakeTrack]; },
  };

  var media = navigator.mediaDevices;
  if (!media) {
    navigator.mediaDevices = media = {};
  }
  media.getUserMedia = function (constraints) {
    return new Promise(function (resolve, reject) {
      var audio = constraints && constraints.audio;
      if (!audio) {
        reject(new Error('native capture only supports audio'));
        return;
      }
      // Double-tap / overlapping start: reject the previous waiter so it
      // cannot hang forever when pendingStart is overwritten.
      if (pendingStart) {
        try { pendingStart.reject(new Error('microphone start superseded')); } catch (e) {}
        pendingStart = null;
      }
      // Open WavRecorder here so「试一句」sees permission / open failures
      // as getUserMedia rejection (same place Chromium used to throw
      // 「Could not start audio source」).
      pendingStart = {
        resolve: function () { resolve(fakeStream); },
        reject: reject,
      };
      post('start', { maxSeconds: 120 });
    });
  };
  if (typeof media.enumerateDevices !== 'function') {
    media.enumerateDevices = function () {
      return Promise.resolve([{
        kind: 'audioinput',
        deviceId: 'xrk-native',
        label: 'XRK Native Microphone',
      }]);
    };
  }

  window.MediaRecorder = NativeMediaRecorder;
  window.__xrkNativeVoiceCapture = true;
})();
''';

/// Handles [hostVoiceCaptureChannel] messages from the Face WebView.
class HostWebViewVoiceCapture {
  HostWebViewVoiceCapture({
    required VoiceBridge voice,
    required Future<void> Function(String js) runJavaScript,
    /// Native open failed after permission — shell toast (WebView tooltips hide on phone).
    void Function(String message)? onCaptureFailed,
  })  : _voice = voice,
        _runJavaScript = runJavaScript,
        _onCaptureFailed = onCaptureFailed;

  final VoiceBridge _voice;
  final Future<void> Function(String js) _runJavaScript;
  final void Function(String message)? _onCaptureFailed;
  var _recording = false;
  /// Bumped on every start/cancel so a superseded open never settles JS.
  var _startGeneration = 0;

  Future<void> onMessage(String raw) async {
    Map<String, Object?> map;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      map = decoded.map((k, v) => MapEntry(k.toString(), v));
    } catch (_) {
      return;
    }
    final op = map['op']?.toString();
    switch (op) {
      case 'start':
        await _start((map['maxSeconds'] as num?)?.toInt() ?? 120);
      case 'stop':
        await _stop();
      case 'cancel':
        await _cancel();
      default:
        break;
    }
  }

  Future<void> _start(int maxSeconds) async {
    final gen = ++_startGeneration;
    if (_recording) {
      _recording = false;
      try {
        await _voice.cancel();
      } catch (e) {
        debugPrint('HostWebViewVoiceCapture preempt cancel: $e');
      }
    }
    try {
      final permission = await _voice.requestPermission();
      if (gen != _startGeneration) return;
      if (permission == VoicePermission.blocked) {
        await _voice.openSettings();
        if (gen != _startGeneration) return;
        _onCaptureFailed?.call('需要麦克风权限——请在系统设置中允许后再试');
        await _failStart('Microphone blocked — allow it in App info, then try again.');
        return;
      }
      if (permission != VoicePermission.granted) {
        if (gen != _startGeneration) return;
        _onCaptureFailed?.call('需要麦克风权限才能语音输入');
        await _failStart('Microphone permission was denied');
        return;
      }
      await _voice.startRecorder(maxSeconds: maxSeconds.clamp(1, 600));
      if (gen != _startGeneration) {
        try {
          await _voice.cancel();
        } catch (_) {}
        return;
      }
      _recording = true;
      await _runJavaScript('window.__xrkVoiceCaptureOnStarted && window.__xrkVoiceCaptureOnStarted(true)');
    } on PlatformException catch (e) {
      if (gen != _startGeneration) return;
      _recording = false;
      final detail = _startFailMessage(e);
      _onCaptureFailed?.call(detail.toast);
      await _failStart(detail.js);
    } catch (e) {
      if (gen != _startGeneration) return;
      _recording = false;
      final raw = e.toString();
      _onCaptureFailed?.call('没能打开麦克风，请关掉占用麦克风的应用后再试');
      await _failStart(raw);
    }
  }

  /// User-facing toast + JS rejection text for a failed WavRecorder open.
  ({String toast, String js}) _startFailMessage(PlatformException e) {
    final code = e.code;
    final msg = (e.message ?? '').trim();
    final busy = code == 'busy'
        || code == 'audio'
        || RegExp(r'already in use|could not be opened|NotReadable', caseSensitive: false)
            .hasMatch(msg);
    if (busy) {
      return (
        toast: '麦克风正被其他应用占用，请关掉后再试',
        js: msg.isNotEmpty ? msg : 'microphone is already in use by another app',
      );
    }
    if (code == 'permission' || RegExp(r'permission', caseSensitive: false).hasMatch(msg)) {
      return (
        toast: '需要麦克风权限才能语音输入',
        js: msg.isNotEmpty ? msg : 'Microphone permission was denied',
      );
    }
    return (
      toast: '没能打开麦克风，请稍后再试',
      js: msg.isNotEmpty ? msg : (code.isNotEmpty ? code : 'Could not start audio source'),
    );
  }

  Future<void> _failStart(String err) async {
    final escaped = jsonEncode(err);
    await _runJavaScript(
      'window.__xrkVoiceCaptureOnStarted && window.__xrkVoiceCaptureOnStarted(false, $escaped)',
    );
  }

  Future<void> _stop() async {
    if (!_recording) {
      await _runJavaScript(
        'window.__xrkVoiceCaptureOnStopped && window.__xrkVoiceCaptureOnStopped("", "not recording")',
      );
      return;
    }
    try {
      final bytes = await _voice.stop();
      _recording = false;
      if (bytes == null || bytes.isEmpty) {
        await _runJavaScript(
          'window.__xrkVoiceCaptureOnStopped && window.__xrkVoiceCaptureOnStopped("", "empty recording")',
        );
        return;
      }
      final b64 = base64Encode(bytes);
      // jsonEncode quotes/escapes the payload for safe JS string literal.
      final lit = jsonEncode(b64);
      await _runJavaScript(
        'window.__xrkVoiceCaptureOnStopped && window.__xrkVoiceCaptureOnStopped($lit)',
      );
    } on PlatformException catch (e) {
      _recording = false;
      final escaped = jsonEncode(e.message ?? e.code);
      await _runJavaScript(
        'window.__xrkVoiceCaptureOnStopped && window.__xrkVoiceCaptureOnStopped("", $escaped)',
      );
    } catch (e) {
      _recording = false;
      final escaped = jsonEncode(e.toString());
      await _runJavaScript(
        'window.__xrkVoiceCaptureOnStopped && window.__xrkVoiceCaptureOnStopped("", $escaped)',
      );
    }
  }

  Future<void> _cancel() async {
    _startGeneration++;
    if (!_recording) {
      await _runJavaScript('window.__xrkVoiceCaptureOnCancel && window.__xrkVoiceCaptureOnCancel()');
      return;
    }
    _recording = false;
    try {
      await _voice.cancel();
    } catch (e) {
      debugPrint('HostWebViewVoiceCapture cancel: $e');
    }
    await _runJavaScript('window.__xrkVoiceCaptureOnCancel && window.__xrkVoiceCaptureOnCancel()');
  }
}
