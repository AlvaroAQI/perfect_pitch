import 'package:flutter/material.dart';
import '../view/exercise_view.dart';
import '../view/result_view.dart';
import '../view/difficulty_view.dart';
import '../model/exercise_model.dart';
import '../model/user_model.dart';

class ExerciseController {
  static String? resultadoSeleccionado;
  static bool? fueCorrecta;
  static String _dificultadSeleccionada = 'M';
  UserModel user = UserModel();
  final String usuario = UserModel().user;

  ExerciseController();

  int _racha = 0;
  int _puntaje = 0;


  ExerciseModel? _ejercicioActual;

  ExerciseModel? get ejercicioActual => _ejercicioActual;
  
  static void setDificultad(String dificultad) {
    _dificultadSeleccionada = dificultad;
  }

  static String getDificultad() {
    return _dificultadSeleccionada;
  }

  Future<void> mostrarEjercicio(BuildContext context, String nombreEjercicio) async {
    resultadoSeleccionado = null;
    fueCorrecta = null;

    final dif = getDificultad();
    
    showLoadingDialog(context);
    switch (nombreEjercicio) {
      case 'Acorde':
        print(dif);
        final acorde = await Acorde.make(dif);
        if (acorde == null) {
          print(">> Error: no se pudo generar el acorde.");
          return;
        }
        _ejercicioActual = acorde;
        break;

      case 'Intervalo':
        final intervalo = await Intervalo.make(dif);
        if (intervalo == null) {
          print(">> Error: no se pudo generar el intervalo.");
          return;
        }
        _ejercicioActual = intervalo;
        break;

      case 'Progresión':
        final progresion = await Progresion.make(dif);
        if (progresion == null) {
          print(">> Error: no se pudo generar la progresión.");
          return;
        }
        _ejercicioActual = progresion;
        break;

      case 'Arpegio':
        final arpegio = await Arpegio.make(dif);
        if (arpegio == null) {
          print(">> Error: no se pudo generar el arpegio.");
          return;
        }
        _ejercicioActual = arpegio;
        break;
      default:
        print(">> Error: tipo de ejercicio no reconocido.");
        return;
    }

    if (_ejercicioActual == null) {
      print(">> Error: no se pudo obtener el ejercicio.");
      return;
    }

    hideLoadingDialog(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExerciseView(
          nombreEjercicio: _ejercicioActual!.nombre,
          alternativasTexto: _ejercicioActual!.alternativas.map((alt) => alt.nombre).join(','),
          controller: this,
        ),
      ),
    );

    return;
  }

  int getRachaTotal() => _racha;

  int getPuntaje() => _puntaje;

  Future<void> mostrarResultado(BuildContext context, String resultado) async {
    resultadoSeleccionado = resultado;

    if (_ejercicioActual == null) {
      print(">> Error: ejercicio no inicializado al mostrar resultado.");
      return;
    }

    final correctas = _ejercicioActual!.alternativas.where((alt) => alt.correctitud).toList();

    if (correctas.isEmpty) {
      print(">> Error: No se encontró una alternativa correcta.");
      return;
    }

    final alternativaCorrecta = correctas.first;
    fueCorrecta = (resultado == alternativaCorrecta.nombre);

    if (fueCorrecta!) {
      _racha++;
      final puntosGanados = _ejercicioActual!.getPuntaje(_racha);
      _puntaje += puntosGanados;
      print("Correcto. +$puntosGanados puntos. Racha: $_racha. Puntaje total: $_puntaje");
      await user.addScore(usuario, puntosGanados);
    } else {
      print("Incorrecto. Racha reiniciada.");
      _racha = 0;
      _puntaje = 0;
    }

    final tipoEjercicio = _ejercicioActual!.nombre;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ResultScreen(controller: this)),
    );

    _ejercicioActual = null;

    await mostrarEjercicio(context, tipoEjercicio);
  }

  Future<void> irACambiarDificultad(BuildContext context) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DifficultyView()),
    );

    if (resultado != null && resultado is String) {
      setDificultad(resultado);
      print("Dificultad seleccionada: $resultado");

      if (_ejercicioActual != null) {
        final nombre = _ejercicioActual!.nombre;
        _racha = 0;
        _puntaje = 0;
        await mostrarEjercicio(context, nombre);
      }
    }
  }

  void reproducirSonido() {
    if (_ejercicioActual == null) {
      print(">> Error: ejercicio no inicializado. No se puede reproducir sonido.");
      return;
    }

    final sonido = _ejercicioActual!.play();
    print(">> Reproduciendo sonido: $sonido");
  }
}

void showLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    },
  );
}

void hideLoadingDialog(BuildContext context) {
  Navigator.of(context, rootNavigator: true).pop();
}