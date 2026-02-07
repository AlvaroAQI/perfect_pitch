import 'package:flutter/material.dart';
import '../controller/exercise_controller.dart';
import '../view/menu_view.dart';



class ResultScreen extends StatefulWidget {
  final ExerciseController controller;
  
  const ResultScreen({Key? key, required this.controller}) : super(key: key);

  @override
  _ResultScreen createState() => _ResultScreen();
}

class _ResultScreen extends State<ResultScreen> {
  late int _racha;
  late int _puntaje;
  bool? _fueCorrecta;
  String? _resultadoSeleccionado;

  @override
  void initState() {
    super.initState();
    _racha = widget.controller.getRachaTotal();
    _puntaje = widget.controller.getPuntaje();
    _fueCorrecta = ExerciseController.fueCorrecta;
    _resultadoSeleccionado = ExerciseController.resultadoSeleccionado;
  }

  @override
  Widget build(BuildContext context) {
    Color colorResultado = _fueCorrecta == true ? Colors.greenAccent : Colors.redAccent;
    String textoResultado = _fueCorrecta == true ? "Respuesta Correcta" : "Respuesta Incorrecta";

    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => MenuScreen()),
          (Route<dynamic> route) => false,
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF121212),
        appBar: AppBar(
          title: const Text('Resultados'),
          foregroundColor: Colors.white,
          backgroundColor: const Color(0xFF1E1E1E),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => MenuScreen()),
                (Route<dynamic> route) => false,
              );
            },
          ),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IntrinsicHeight(
                    child: Card(
                      color: const Color(0xFF1E1E1E),
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 16,
                        ),
                        child: Column(
                          children: [
                            _buildResultadoLinea(
                              label: 'Puntaje obtenido:',
                              valor: _puntaje.toString(),
                            ),
                            const Divider(color: Colors.grey, height: 24),
                            _buildResultadoLinea(
                              label: 'Racha obtenida:',
                              valor: _racha.toString(),
                            ),
                            const Divider(color: Colors.grey, height: 24),
                            _buildResultadoLinea(
                              label: 'Respuesta seleccionada:',
                              valor: _resultadoSeleccionado ?? "-",
                              valorColor: colorResultado,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              textoResultado,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: colorResultado,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C2C2C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                          textStyle: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                        ),
                        child: const Text('Siguiente'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultadoLinea({
    required String label,
    required String valor,
    Color valorColor = Colors.white,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 20,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          valor,
          style: TextStyle(
            fontSize: 22,
            color: valorColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}