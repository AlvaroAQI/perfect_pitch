class Metronomo {
  String _audio = 'assets/audio/metronomo_audio.mp3'; 
  bool _estado = false;
  int _bpm = 120;

  String get audio => _audio;
  bool get estado => _estado;
  int get bpm => _bpm;

  set audio(String newAudio) {
    _audio = newAudio;
  }

  set estado(bool newEstado) {
    _estado = newEstado;
  }

  set bpm(int newBpm) {
    if (newBpm > 40 && newBpm <= 200) {
      _bpm = newBpm;
    }
  }

  void aumentarBPM([int incremento = 1]) {
    int nuevoBpm = _bpm + incremento;
    if (nuevoBpm <= 200) {
      _bpm = nuevoBpm;
    }
  }

  void disminuirBPM([int decremento = 1]) {
    int nuevoBpm = _bpm - decremento;
    if (nuevoBpm > 40) {
      _bpm = nuevoBpm;
    }
  }

  void pausarMetronomo() {
    _estado = false;
  }

  void iniciarMetronomo() {
    _estado = true;
  }

  void solicitarAudio(String nuevoAudio) {
    _audio = nuevoAudio;
  }

  void resetAudioDefault() {
    _audio = 'assets/audio/metronomo_audio.mp3';
  }
}