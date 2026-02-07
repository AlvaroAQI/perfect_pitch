

import 'dart:convert';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';


class BytesSource extends StreamAudioSource {
  final List<int> bytes;
  BytesSource(this.bytes);

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    start ??= 0;
    end ??= bytes.length;
    return StreamAudioResponse(
      sourceLength: bytes.length,
      contentLength: end - start,
      offset: start,
      stream: Stream.value(bytes.sublist(start, end)),
      contentType: 'audio/mpeg',
    );
  }
}


class Nota {
  final String nombre;
  final int octava;
  final List<int> sonido;
  final int posicion;

  Nota({
    required this.nombre,
    required this.octava,
    required this.sonido,
    required this.posicion,
  });


  Future<void> play() async {
    try {
      final player = AudioPlayer();
      final audio = Uint8List.fromList(sonido);
      await player.setAudioSource(BytesSource(audio));
      await player.setVolume(0.3);
      await player.play();
      await player.dispose();
    } catch (e) {
      print('Error reproduciendo nota ${nombre}${octava}: ${e}');
    }
  }

factory Nota.fromJson(Map<String, dynamic> json) {
  final audioBase64 = json['note_audio'];
  if (audioBase64 == null || audioBase64 is! String) {
    throw Exception('Nota sin audio: ${json['note_name']}${json['note_octave']}');
  }

  return Nota(
    nombre: json['note_name'] ?? '???',
    octava: json['note_octave'] ?? 0,
    sonido: base64Decode(audioBase64),
    posicion: json['note_position'] ?? 0,
  );
}


  String get clave => '${nombre}${octava}';
}


class TeclaPiano {
  final String nota;
  final int octava;
  final bool esNegra;
  final int? whiteIndex;

  TeclaPiano({
    required this.nota,
    required this.octava,
    required this.esNegra,
    this.whiteIndex,
  });

  String get fullNote => '${nota}${octava}';
  
  bool get isSharp => nota.contains('#');
}


class PianoModel {
  final Map<String, Nota> _notas = {};
  

  static const List<Map<String, dynamic>> _octavePattern = [
    {'note': 'C', 'esNegra': false},
    {'note': 'C#', 'esNegra': true, 'whiteIndex': 0},
    {'note': 'D', 'esNegra': false},
    {'note': 'D#', 'esNegra': true, 'whiteIndex': 1},
    {'note': 'E', 'esNegra': false},
    {'note': 'F', 'esNegra': false},
    {'note': 'F#', 'esNegra': true, 'whiteIndex': 3},
    {'note': 'G', 'esNegra': false},
    {'note': 'G#', 'esNegra': true, 'whiteIndex': 4},
    {'note': 'A', 'esNegra': false},
    {'note': 'A#', 'esNegra': true, 'whiteIndex': 5},
    {'note': 'B', 'esNegra': false},
  ];

PianoModel.fromJson(Map<String, dynamic> json) {
  final notasJson = json['notas'] as List;

  for (var notaJson in notasJson) {
    try {
      final audioEncoded = notaJson['note_audio'];
      if (audioEncoded == null || audioEncoded is! String) {
        print('Nota sin audio válido: $notaJson');
        continue;
      }

      final nota = Nota.fromJson(notaJson);
      _notas[nota.clave] = nota;
    } catch (e) {
      print('Error procesando nota: $notaJson');
      print('   $e');
    }
  }
}



  Nota? getNote(String noteName, int octave) {
    final clave = '${noteName}${octave}';
    return _notas[clave];
  }

  // Obtener todas las teclas en un rango de octavas
  List<TeclaPiano> getTeclasEnRango(int octavaInicio, int octavaFin) {
    List<TeclaPiano> teclas = [];
    
    for (int octava = octavaInicio; octava <= octavaFin; octava++) {
      for (var pattern in _octavePattern) {
        final noteName = pattern['note'] as String;
        final esNegra = pattern['esNegra'] as bool;
        final whiteIndex = pattern['whiteIndex'] as int?;

        if (_notas.containsKey('${noteName}${octava}')) {
          teclas.add(TeclaPiano(
            nota: noteName,
            octava: octava,
            esNegra: esNegra,
            whiteIndex: whiteIndex,
          ));
        }
      }
    }
    
    return teclas;
  }

  // Obtener solo las teclas blancas en un rango
  List<TeclaPiano> getTeclasBlancasEnRango(int octavaInicio, int octavaFin) {
    return getTeclasEnRango(octavaInicio, octavaFin)
        .where((tecla) => !tecla.esNegra)
        .toList();
  }

  // Obtener solo las teclas negras en un rango
  List<TeclaPiano> getTeclasNegrasEnRango(int octavaInicio, int octavaFin) {
    return getTeclasEnRango(octavaInicio, octavaFin)
        .where((tecla) => tecla.esNegra)
        .toList();
  }


  List<int> getOctavasDisponibles() {
    Set<int> octavas = {};
    for (var nota in _notas.values) {
      octavas.add(nota.octava);
    }
    return octavas.toList()..sort();
  }

  Map<String, int> getRangoOctavas() {
    final octavas = getOctavasDisponibles();
    if (octavas.isEmpty) return {'min': 0, 'max': 0};
    return {
      'min': octavas.first,
      'max': octavas.last,
    };
  }


  Map<String, Nota> get todasLasNotas => Map.unmodifiable(_notas);


  void dispose() {
    _notas.clear();
  }
}