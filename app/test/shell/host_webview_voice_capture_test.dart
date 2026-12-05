import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xrk_app/shell/host_webview_mic.dart';
import 'package:xrk_app/ui/chat/voice/voice_bridge.dart';

class _FakeVoice implements VoiceBridge {
  VoicePermission permission = VoicePermission.granted;
  Uint8List? wav;
  Object? startError;
  final calls = <String>[];

  @override
  Future<VoiceCapabilities> capabilities() async =>
      const VoiceCapabilities(recognizer: false, recorder: true);

  @override
  Future<VoicePermission> requestPermission() async {
    calls.add('permission');
    return permission;
  }

  @override
  Future<void> openSettings() async => calls.add('settings');

  @override
  Stream<VoiceEvent> get events => const Stream.empty();

  @override
  Future<void> startRecognizer({String? language}) async {}

  @override
  Future<void> startRecorder({required int maxSeconds}) async {
    calls.add('start:$maxSeconds');
    if (startError != null) {
      final err = startError!;
      startError = null;
      throw err;
    }
  }

  @override
  Future<Uint8List?> stop() async {
    calls.add('stop');
    return wav;
  }

  @override
  Future<void> cancel() async => calls.add('cancel');
}

void main() {
  test('bridge JS is idempotent guard + channel gate', () {
    expect(hostNativeVoiceCaptureBridgeJs, contains('__xrkNativeVoiceCapture'));
    expect(hostNativeVoiceCaptureBridgeJs, contains('XrkVoiceCapture'));
    expect(hostNativeVoiceCaptureBridgeJs, contains('Could not start audio source'));
    expect(hostVoiceCaptureChannel, 'XrkVoiceCapture');
  });

  test('start → WavRecorder; stop returns base64 to JS', () async {
    final voice = _FakeVoice()..wav = Uint8List.fromList([1, 2, 3, 4]);
    final js = <String>[];
    final capture = HostWebViewVoiceCapture(
      voice: voice,
      runJavaScript: (s) async => js.add(s),
    );

    await capture.onMessage(jsonEncode({'op': 'start', 'maxSeconds': 60}));
    expect(voice.calls, ['permission', 'start:60']);
    expect(js.single, contains('__xrkVoiceCaptureOnStarted(true)'));

    js.clear();
    await capture.onMessage(jsonEncode({'op': 'stop'}));
    expect(voice.calls.last, 'stop');
    expect(js.single, contains(base64Encode(voice.wav!)));
  });

  test('start failure surfaces Chromium-style message path', () async {
    final voice = _FakeVoice()
      ..startError = PlatformException(code: 'busy', message: 'microphone is already in use by another app');
    final js = <String>[];
    final toasts = <String>[];
    final capture = HostWebViewVoiceCapture(
      voice: voice,
      runJavaScript: (s) async => js.add(s),
      onCaptureFailed: toasts.add,
    );

    await capture.onMessage(jsonEncode({'op': 'start'}));
    expect(js.single, contains('__xrkVoiceCaptureOnStarted(false'));
    expect(js.single, contains('already in use'));
    expect(toasts.single, contains('占用'));
  });

  test('permission denied toasts and rejects start', () async {
    final voice = _FakeVoice()..permission = VoicePermission.denied;
    final js = <String>[];
    final toasts = <String>[];
    final capture = HostWebViewVoiceCapture(
      voice: voice,
      runJavaScript: (s) async => js.add(s),
      onCaptureFailed: toasts.add,
    );

    await capture.onMessage(jsonEncode({'op': 'start'}));
    expect(voice.calls, ['permission']);
    expect(js.single, contains('__xrkVoiceCaptureOnStarted(false'));
    expect(toasts.single, contains('权限'));
  });
}
