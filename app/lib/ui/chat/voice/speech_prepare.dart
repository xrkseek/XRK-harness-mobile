// Kick Host SenseVoice download when the mic is granted or dictation starts.
// Fire-and-forget: progress shows in Host Settings → Plugins → ASR / speech/catalog.

import 'package:xrk_client/xrk_client.dart';

const senseVoiceLocalId = 'sensevoice-local';

/// Start (or join) Host preparation when the selected local model is not usable.
Future<void> ensureSpeechPrepared(XrkClient? client) async {
  if (client == null || !client.canTranscribe) return;
  try {
    final catalog = await client.speechCatalog().timeout(const Duration(seconds: 6));
    final selected = catalog?.selected;
    final id = selected?.id ?? catalog?.providerId ?? senseVoiceLocalId;
    final phase = selected?.phase;
    if (selected != null && selected.usable) return;
    if (phase == 'downloading' || phase == 'checking' || phase == 'loading' || phase == 'waking') {
      return;
    }
    await client.prepareSpeech(id);
  } catch (_) {
    // Host offline, older Face, or tunnel without speech — composer falls back.
  }
}
