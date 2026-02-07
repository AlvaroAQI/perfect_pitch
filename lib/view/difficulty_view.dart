import 'package:flutter/material.dart';
import '../controller/difficulty_controller.dart';

class DifficultyView extends StatelessWidget {
  final DifficultyController _controller = DifficultyController();

  DifficultyView({super.key});

  void _handleSeleccion(BuildContext context, String dificultad) {
    String abreviatura;
    switch (dificultad) {
      case 'Fácil':
        abreviatura = _controller.seleccionarFacil();
        break;
      case 'Media':
        abreviatura = _controller.seleccionarMedia();
        break;
      case 'Difícil':
        abreviatura = _controller.seleccionarDificil();
        break;
      default:
        abreviatura = "M";
    }
    Navigator.pop(context, abreviatura);
  }


  Color _getButtonColor(String dificultad) {
    switch (dificultad) {
      case 'Fácil':
        return Colors.green[600]!;
      case 'Media':
        return Colors.amber[700]!;
      case 'Difícil':
        return Colors.red[600]!;
      default:
        return Colors.grey[800]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> dificultades = ['Fácil', 'Media', 'Difícil'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar Dificultad'),
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFF121212),
      body: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: dificultades.map((dificultad) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: InkWell(
                onTap: () => _handleSeleccion(context, dificultad),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: _getButtonColor(dificultad),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 6,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      dificultad,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}