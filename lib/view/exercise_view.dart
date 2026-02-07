import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controller/exercise_controller.dart';
import '../view/menu_view.dart';


class ExerciseView extends StatefulWidget {
  final String nombreEjercicio;
  final String alternativasTexto;
  final ExerciseController controller;
 

  const ExerciseView({
    Key? key,
    required this.nombreEjercicio,
    required this.alternativasTexto,
    required this.controller,
  }) : super(key: key);

  @override
  State<ExerciseView> createState() => _ExerciseViewState();
}

class _ExerciseViewState extends State<ExerciseView> {
  late final ExerciseController _controller;
  late int _racha;
  late int _puntaje;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _controller = widget.controller;

    _racha = _controller.getRachaTotal();
    _puntaje = _controller.getPuntaje();

    _controller.reproducirSonido();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> alternativas = widget.alternativasTexto.split(',');

    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => MenuScreen()),
          (Route<dynamic> route) => false,
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text('Ejercitar: ${widget.nombreEjercicio}'),
          backgroundColor: Colors.grey[900],
          foregroundColor: Colors.white,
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
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              _buildInfoColumn(),
              const SizedBox(width: 24),
              _buildAlternativasPanel(alternativas),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoColumn() {
    return Expanded(
      flex: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _infoCard("Racha Total", _racha.toString()),
          const SizedBox(height: 12),
          _infoCard("Puntaje Obtenido", _puntaje.toString()),
          const Spacer(),
          _controlButton("Cambiar Dificultad", Colors.grey[800]!, () async {
            await _controller.irACambiarDificultad(context);
          }),
          const SizedBox(height: 10),
          _controlButton("Oír nuevamente", Colors.grey[700]!, () {
            _controller.reproducirSonido();
          }),
        ],
      ),
    );
  }

  Widget _buildAlternativasPanel(List<String> alternativas) {
    return Expanded(
      flex: 2,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              "Alternativas",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: alternativas.map((alt) {
                    return ElevatedButton(
                      onPressed: () async {
                        await _controller.mostrarResultado(context, alt);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[850],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 18,
                        ),
                        textStyle: const TextStyle(fontSize: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(alt),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String titulo, String contenido) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        "$titulo\n$contenido",
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _controlButton(String label, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        textStyle: const TextStyle(fontSize: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(label),
    );
  }
}