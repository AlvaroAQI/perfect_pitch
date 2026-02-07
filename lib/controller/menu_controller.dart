import 'package:flutter/material.dart';
import '../controller/exercise_controller.dart';
import 'package:perfect_pitch/controller/metronome_controller.dart';
import 'package:perfect_pitch/view/metronome_view.dart';
import '../controller/friends_controller.dart';
import 'package:perfect_pitch/view/piano_view.dart'; 

class MenuControllerApp {
  final ControladorMetronomo _metronomeController = ControladorMetronomo();
  

  void EjercicioMusical(BuildContext context, String ejerSelec) {
    ExerciseController ejercicioController = ExerciseController();
    ejercicioController.mostrarEjercicio(context, ejerSelec);
  }
  
  void HerramientaMusical(BuildContext context, String herrSelec) {
    print(">> Herramienta seleccionada: $herrSelec");
    
    if (herrSelec == 'Metrónomo') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VistaMetronomo(controller: _metronomeController),
        ),
      );
    } else if (herrSelec == 'Piano') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VistaPiano(), 
        ),
      );
    }
  }

  void friendList(BuildContext context) {
    FriendController ejercicioController = FriendController();
    ejercicioController.listaAmigos(context);
  }
}