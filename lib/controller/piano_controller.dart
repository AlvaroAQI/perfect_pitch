
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../model/piano_model.dart';
import 'package:just_audio/just_audio.dart';

class PianoController extends ChangeNotifier {
  PianoModel? _model;
  bool _isLoading = true;
  String? _errorMessage;


  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PianoModel? get model => _model;

  PianoController() {
    _cargarNotasDesdeServidor();
  }


  Future<void> _cargarNotasDesdeServidor() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners(); 

      final uri = Uri.parse("http://10.0.2.2:5000/piano");
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _model = PianoModel.fromJson(data);
        _isLoading = false;

      } else {
        _errorMessage = "Error del servidor: ${response.statusCode}";
        _isLoading = false;
      }
    } catch (e) {
      _errorMessage = "Error de conexión: $e";
      _isLoading = false;
      print('Error cargando notas: $e');
    } finally {
      notifyListeners(); 
    }
  }

  Future<void> playNote(String noteName, String octave) async {
    if (_model == null) {
      print('Modelo no cargado aún');
      return;
    }

    try {
      final nota = _model!.getNote(noteName, int.parse(octave));
      if (nota != null) {
        await nota.play();
      } else {
        print('Nota no encontrada: $noteName$octave');
      }
    } catch (e) {
      print('Error reproduciendo nota $noteName$octave: $e');
    }
  }

  // Obtener teclas de octavas específicas
  List<TeclaPiano> getTeclasParaOctavas(int octavaInicio, int octavaFin) {
    if (_model == null) return [];
    return _model!.getTeclasEnRango(octavaInicio, octavaFin);
  }

  bool existeNota(String noteName, int octave) {
    if (_model == null) return false;
    return _model!.getNote(noteName, octave) != null;
  }

  List<int> getOctavasDisponibles() {
    if (_model == null) return [];
    return _model!.getOctavasDisponibles();
  }



  @override
  void dispose() {
    _model?.dispose();
    super.dispose(); 
  }
}