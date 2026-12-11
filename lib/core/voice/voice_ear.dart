import 'dart:math' as math;
import 'dart:typed_data';

/// Una toma por toque del botón: arranca cuando la persona habla y termina con
/// una pausa, al llegar al tope o cuando se cierra a mano con [finish].
class VoiceEar {
  VoiceEar({
    this.sampleRate = 16000,
    this.endSilence = const Duration(milliseconds: 1300),
    this.maxTake = const Duration(seconds: 20),
  });

  final int sampleRate;

  /// Pausa que cierra la frase. Larga para dictar varias series de corrido.
  final Duration endSilence;
  final Duration maxTake;

  final List<int> _pcm = [];
  bool _listening = false;
  bool _speaking = false;
  int _speechMs = 0;
  int _silenceMs = 0;
  int _elapsedMs = 0;

  static const speechRms = 280.0;
  static const minLoud = Duration(milliseconds: 200);

  /// El arranque de la frase («hice dropsets…») suele ir más bajo que el resto.
  static const _preRoll = Duration(milliseconds: 1200);

  bool get listening => _listening;

  bool get heardSpeech => _speaking;

  void begin() {
    _listening = true;
    _clear();
  }

  void cancel() {
    _listening = false;
    _clear();
  }

  /// Cierra la toma y devuelve lo dicho, o null si no habló.
  Uint8List? finish() {
    if (!_listening) return null;
    final spoken = _speechMs;
    final bytes = Uint8List.fromList(_pcm);
    cancel();
    if (spoken < minLoud.inMilliseconds) return null;
    return bytes;
  }

  /// PCM listo cuando la frase termina. Si devuelve null y [listening] pasó a
  /// false, la toma acabó sin voz.
  Uint8List? add(Uint8List chunk) {
    if (!_listening || chunk.length < 2) return null;
    final data = ByteData.sublistView(chunk);
    var sum = 0.0;
    var count = 0;
    for (var i = 0; i + 1 < chunk.length; i += 2) {
      final sample = data.getInt16(i, Endian.little);
      sum += sample * sample;
      count++;
    }
    if (count == 0) return null;

    final rms = math.sqrt(sum / count);
    final ms = (count * 1000) ~/ sampleRate;
    final loud = rms >= speechRms;
    _pcm.addAll(chunk);
    _elapsedMs += ms;

    if (!_speaking) {
      if (!loud) {
        final keep = sampleRate * _preRoll.inMilliseconds ~/ 1000 * 2;
        if (_pcm.length > keep) _pcm.removeRange(0, _pcm.length - keep);
        if (_elapsedMs >= maxTake.inMilliseconds) cancel();
        return null;
      }
      _speaking = true;
      _elapsedMs = ms;
    }

    if (loud) {
      _speechMs += ms;
      _silenceMs = 0;
    } else {
      _silenceMs += ms;
    }

    final ended = _silenceMs >= endSilence.inMilliseconds ||
        _elapsedMs >= maxTake.inMilliseconds;
    if (!ended) return null;
    return finish();
  }

  void _clear() {
    _pcm.clear();
    _speaking = false;
    _speechMs = 0;
    _silenceMs = 0;
    _elapsedMs = 0;
  }
}

/// PCM 16-bit mono a WAV, para mandarlo a transcribir.
Uint8List pcm16ToWav(Uint8List pcm, {int sampleRate = 16000}) {
  final dataSize = pcm.length;
  final out = BytesBuilder(copy: false);
  void bytes(List<int> value) => out.add(value);
  void ascii(String value) => bytes(value.codeUnits);
  void u32(int value) {
    final data = ByteData(4)..setUint32(0, value, Endian.little);
    bytes(data.buffer.asUint8List());
  }

  void u16(int value) {
    final data = ByteData(2)..setUint16(0, value, Endian.little);
    bytes(data.buffer.asUint8List());
  }

  ascii('RIFF');
  u32(36 + dataSize);
  ascii('WAVE');
  ascii('fmt ');
  u32(16);
  u16(1);
  u16(1);
  u32(sampleRate);
  u32(sampleRate * 2);
  u16(2);
  u16(16);
  ascii('data');
  u32(dataSize);
  bytes(pcm);
  return out.toBytes();
}
