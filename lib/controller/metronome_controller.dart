import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import '../model/metronomo.dart';

class ControladorMetronomo {
  // Instancia del modelo Metronomo 
  Metronomo _metronomo = Metronomo();
  
  // Reproductor de audio para los sonidos del metrónomo usando audioplayers
  AudioPlayer _audioPlayer = AudioPlayer();
  
  // Timer que controla el bpm
  Timer? _timer;



  // Métodos de control de audio

  /// Reproduce el sonido del beat del metrónomo
  Future<void> _reproducirBeat() async {
    try {
      await _audioPlayer.play(AssetSource(_metronomo.audio.replaceFirst('assets/', '')));
    } catch (e) {
      print('Error playing audio: $e');
    }
  }

  /// Calcula el intervalo en milisegundos basado en el BPM actual
  void _iniciarTimer() {
    _pararTimer();
    
    // Calcula el intervalo: 60000ms (1 minuto) / BPM = milisegundos entre beats
    int intervalMs = (60000 / _metronomo.bpm).round();
    
    // Crea un timer periódico que se ejecuta cada intervalo calculado
    _timer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
      if (_metronomo.estado) {
        _reproducirBeat();
      } else {
        _pararTimer();
      }
    });
  }

  /// Detiene y limpia el timer del metrónomo
  void _pararTimer() {
    _timer?.cancel(); // Cancela el timer si existe
    _timer = null;    // Limpia la referencia
  }

  // Métodos de control de BPM existentes

  bool habilitar_cb_disBPM() {
    return _metronomo.bpm > 40;
  }


  void solicitar_aumBPM() {
    if (_metronomo.bpm < 200) {
      _metronomo.aumentarBPM(1);
      // Si está reproduciéndose, reinicia el timer con el nuevo BPM
      if (_metronomo.estado) {
        _iniciarTimer();
      }
    }
  }

  void solicitar_disBPM() {
    if (_metronomo.bpm > 40) {
      _metronomo.disminuirBPM(1);
      // Si está reproduciéndose, reinicia el timer con el nuevo BPM
      if (_metronomo.estado) {
        _iniciarTimer();
      }
    }
  }

  bool habilitar_cb_aumBPM() {
    return _metronomo.bpm < 200;
  }

  /// Inicia la reproducción del metrónomo
  /// Cambia el estado del modelo e inicia el timer
  void solicitar_reproducir() {
    _metronomo.iniciarMetronomo();
    _iniciarTimer();
  }

  /// Pausa la reproducción del metrónomo
  /// Cambia el estado del modelo y detiene el timer
  void solicitar_pausar() {
    _metronomo.pausarMetronomo();
    _pararTimer();
  }

  bool habilitar_cb_reproducir() {
    return !_metronomo.estado;
  }

  bool habilitar_cb_pausar() {
    return _metronomo.estado;
  }


  Future<void> precargar_audio() async {
    try {
      // Configura la fuente de audio sin reproducir, removiendo 'assets/' del path
      await _audioPlayer.setSource(AssetSource(_metronomo.audio.replaceFirst('assets/', '')));
    } catch (e) {
      // Maneja errores de precarga de audio
      print('Error preloading audio: $e');
    }
  }

  // Método de limpieza

  /// Detiene timers y libera el reproductor de audio
  void dispose() {
    _pararTimer();           // Detiene el timer
    _audioPlayer.dispose();  // Libera recursos del reproductor
  }

  // Getters para acceso de solo lectura

  /// Getter que expone el modelo del metrónomo
  Metronomo get metronomo => _metronomo;

  /// Getter que retorna el archivo de audio actual
  String get audioActual => _metronomo.audio;

  /// Getter que indica si el metrónomo está reproduciéndose
  bool get estaReproduciendo => _metronomo.estado;
}