import 'dart:convert';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';
import 'dart:ui';
import 'package:http/http.dart' as http;
import 'package:perfect_pitch/controller/exercise_controller.dart';
import 'dart:math';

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


class Alternativa {
  final String nombre;
  final bool correctitud;

  Alternativa(this.nombre, this.correctitud);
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
      print('Failed playing note ${nombre}: ${e}');
    }
  }
}

class ExerciseModel {
  String nombre;
  final List<Alternativa> alternativas;
  final String dif_sel;
  final List<Nota> notas;
  
  ExerciseModel({
    required this.nombre,
    required this.alternativas,
    required this.dif_sel,
    required this.notas,
  });

  Future<void> play() async {}

  int getPuntaje(int racha) {
    if (racha <= 0) return 0;

    int d;
    switch (dif_sel) {
      case 'E': d = 100; break;
      case 'M': d = 250; break;
      case 'H': d = 400; break;
      default: d = 100; break;
    }

    final double logRacha = log(racha);
    final int puntuacion = d + (d * logRacha).floor();
    return puntuacion;
  }
}

class Progresion extends ExerciseModel {
  final String cadencia;
  final String tonalidad;

  Progresion(
    this.cadencia,
    this.tonalidad, {
    required super.nombre,
    required super.alternativas,
    required super.notas,
    required super.dif_sel,
  });

  static Future<Progresion?> make(String _dif_sel) async {
    final uri = Uri.parse(
      "http://10.0.2.2:5000/exercise/progression/generate?dif_sel=${_dif_sel}",
    );

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final cadencia = data['cadence'];
        final tonalidad = data['tonality'];

        final all_cadences = [
          'ii V I Mayor',
          ' ii V i Menor',
          'Plagal Mayor',
          'Plagal Menor',
        ];
        print("Made note list!");
        final List<Nota> list_notas = (data['matrix_notes'] as List)
            .expand((row) => (row as List).map<Nota>((noteJson) {
          return Nota(
            nombre: noteJson['note_name'],
            octava: noteJson['note_octave'],
            posicion: noteJson['note_position'],
            sonido: base64.decode(noteJson['note_audio']),
          );
        })).toList();

        final alternative_true = Alternativa(cadencia, true);

        final alternative_wrong =
            all_cadences.where((c) => c != cadencia).toList()..shuffle();

        final alternatives = [
          alternative_true,
          ...alternative_wrong.take(3).map((c) => Alternativa(c, false)),
        ]..shuffle();

        return Progresion(
          cadencia,
          tonalidad,
          nombre: "Progresión",
          dif_sel: _dif_sel,
          notas: list_notas,
          alternativas: alternatives,
        );
      } else {
        print(">> Server Error: ${response.statusCode}");
      }
    } catch (e) {
      print('Connection Error: $e');
    }
    return null;
  }

  @override
  Future<void> play() async {
    for (int i = 0; i < notas.length; i += 4 ) {
      final slice = notas.sublist(i,i+4);
      for (var nota in slice) {
        nota.play();
      }
      await Future.delayed(Duration(seconds: 1));
    }
  }
}

class Acorde extends ExerciseModel {
  final String calidad;
  final String tonalidad;
  final String inversion;

  Acorde(
    this.calidad,
    this.tonalidad,
    this.inversion, {
    required super.nombre,
    required super.alternativas,
    required super.notas,
    required super.dif_sel,
  });

  static Future<Acorde?> make(String _dif_sel) async {
    final uri = Uri.parse(
      "http://10.0.2.2:5000/exercise/chord/generate?dif_sel=${_dif_sel}",
    );

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final correct = data['quality'];

        final alternative_true = Alternativa(correct, true);
        final all_alts = List<String>.from(data['alternatives']);
        final alternative_false = all_alts.where((c) => c != correct).toList()
          ..shuffle();


        final alternatives = [
          alternative_true,
          ...alternative_false.map((q) => Alternativa(q, false)),
        ]..shuffle();

        final json_notes = data['list_notes'] as List<dynamic>;

        final List<Nota> list_notes = json_notes.map((note) {
          return Nota(
            nombre: note['nombre'],
            octava: note['octava'],
            sonido: base64Decode(note['audio']),
            posicion: note['posicion'],
          );
        }).toList();

        return Acorde(
          data['quality'],
          data['tonality'],
          data['inversion'],
          nombre: "Acorde",
          dif_sel: _dif_sel,
          notas: list_notes,
          alternativas: alternatives,
        );
      } else {
        print("Something went wrong!");
        print(">> Server Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print('Connection Error: ${e}');
      return null;
    }
  }

  @override
  Future<void> play() async {
    for(var nota in notas) {
      nota.play();
    }
  }
}

class Intervalo extends ExerciseModel {
  final String tipo;

  Intervalo(
    this.tipo, {
    required super.alternativas,
    required super.nombre,
    required super.notas,
    required super.dif_sel,
  });

  static Future<Intervalo?> make(String _dif_sel) async {
    final uri = Uri.parse(
      "http://10.0.2.2:5000/exercise/interval/generate?dif_sel=${_dif_sel}",
    );

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final all_intervals = [
          "Unísono",
          "Segunda Menor",
          "Segunda Mayor",
          "Tercera Menor",
          "Tercera Mayor",
          "Cuarta Justa",
          "Cuarta Aumentada",
          "Quinta Justa",
          "Quinta Disminuida",
          "Quinta Aumentada",
          "Sexta Menor",
          "Sexta Mayor",
          "Septima Menor",
          "Septima Mayor",
          "Octava",
        ];

        final correct = data['respuesta'];

        final alternative_true = Alternativa(correct, true);
        final alternative_wrong =
            all_intervals.where((q) => q != correct).toList()..shuffle();

        final alternatives = [
          alternative_true,
          ...alternative_wrong.take(3).map((q) => Alternativa(q, false)),
        ]..shuffle();


        final json_notes = data['list_notes'] as List<dynamic>;

        final List<Nota> list_notes = json_notes.map((note) {
          return Nota(
            nombre: note['nombre'],
            octava: note['octava'],
            sonido: base64Decode(note['audio']),
            posicion: note['posicion'],
          );
        }).toList();

        return Intervalo(
          data['respuesta'],
          alternativas: alternatives,
          nombre: "Intervalo",
          notas: list_notes,
          dif_sel: _dif_sel,
        );
      } else {
        print(">> Server Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print('Connection Error: ${e}');
      return null;
    }
  }

  @override
  Future<void> play() async {
    notas[0].play();
    await Future.delayed(Duration(seconds: 1));
    notas[1].play();
  }
}

class Arpegio extends Acorde {
  Arpegio(
    super.calidad,
    super.tonalidad,
    super.inversion, {
    required super.nombre,
    required super.alternativas,
    required super.notas,
    required super.dif_sel,
  });

  @override
  Future<void> play() async {
    for (var nota in notas) {
      try {
        nota.play();
        await Future.delayed(Duration(milliseconds: 200));
      } catch (e) {
        print('Could not play ${nota.nombre}: $e');
      }
    }
  }

  static Future<Arpegio?> make(String _dif_sel) async {
    try {
      Acorde? aux = await Acorde.make(_dif_sel);
      if (aux == null)
        throw('Server returned null!');
      return Arpegio(
        aux.calidad,
        aux.tonalidad,
        aux.inversion,
        nombre: "Arpegio",
        alternativas: aux.alternativas,
        notas: aux.notas,
        dif_sel: aux.dif_sel
      );
    } catch(e) {
      print('Could not make Arpegio: ${e}');
      return null;
    }

  }
}
