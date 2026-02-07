import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controller/piano_controller.dart';
import '../model/piano_model.dart';

class VistaPiano extends StatefulWidget {
  @override
  _VistaPianoState createState() => _VistaPianoState();
}

class _VistaPianoState extends State<VistaPiano> {
  final double whiteKeyHeight = 300.0;
  final double blackKeyHeight = 180.0;

  late PianoController controller;
  
  int currentOctave = 2;
  Set<String> pressedKeys = {};

  @override
  void initState() {
    super.initState();
    controller = PianoController();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    
    // Escuchar cambios en el controlador
    _setupControllerListener();
  }

  void _setupControllerListener() {
    // Refresca la UI cuando el controlador termine de cargar
    controller.addListener(() {
      if (mounted) {
        setState(() {
          // Ajustar octava actual según el rango disponible
          if (controller.model != null) {
            final rango = controller.model!.getRangoOctavas();
            if (currentOctave < rango['min']!) {
              currentOctave = rango['min']!;
            } else if (currentOctave > rango['max']! - 1) {
              currentOctave = rango['max']! - 1;
            }
          }
        });
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  void _solicitarCambioOctava(int direccion) {
    if (controller.model == null) return;
    
    final rango = controller.model!.getRangoOctavas();
    final nuevaOctava = currentOctave + direccion;
    
    if (nuevaOctava >= rango['min']! && nuevaOctava <= rango['max']! - 1) {
      setState(() {
        currentOctave = nuevaOctava;
        pressedKeys.clear(); 
      });
    }
  }

  Future<void> _presionarTecla(String fullNote) async {
    setState(() {
      pressedKeys.add(fullNote);
    });
    
  
    final match = RegExp(r'^([A-G]#?)(\d)$').firstMatch(fullNote);
    if (match != null) {
      final noteName = match.group(1)!;
      final octave = match.group(2)!;
      await controller.playNote(noteName, octave);
    }
  }

  void _liberarTecla(String fullNote) {
    setState(() {
      pressedKeys.remove(fullNote);
    });
  }

  Widget _buildWhiteKey(TeclaPiano key, double left, double width) {
    final fullNote = key.fullNote;
    final isPressed = pressedKeys.contains(fullNote);

    return Positioned(
      left: left,
      child: GestureDetector(
        onTapDown: (_) => _presionarTecla(fullNote),
        onTapUp: (_) => _liberarTecla(fullNote),
        onTapCancel: () => _liberarTecla(fullNote),
        child: Container(
          width: width,
          height: whiteKeyHeight,
          decoration: BoxDecoration(
            color: isPressed ? Color(0xFFE0E0E0) : Colors.white,
            border: Border.all(color: Color(0xFF2C2C2C), width: 2),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                fullNote,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF2C2C2C),
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBlackKey(TeclaPiano key, double leftOffset, double width) {
    final fullNote = key.fullNote;
    final isPressed = pressedKeys.contains(fullNote);

    return Positioned(
      left: leftOffset,
      child: GestureDetector(
        onTapDown: (_) => _presionarTecla(fullNote),
        onTapUp: (_) => _liberarTecla(fullNote),
        onTapCancel: () => _liberarTecla(fullNote),
        child: Container(
          width: width,
          height: blackKeyHeight,
          decoration: BoxDecoration(
            color: isPressed ? Color(0xFF404040) : Color(0xFF2C2C2C),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(6)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.6),
                blurRadius: 4,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                fullNote,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navButton(IconData icon, VoidCallback onPressed, bool enabled) {
    return Container(
      width: 50,
      height: 50,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? Color(0xFF2C2C2C) : Colors.grey,
          foregroundColor: Colors.white,
          shape: CircleBorder(side: BorderSide(color: Colors.white24)),
          padding: EdgeInsets.zero,
          elevation: 8,
        ),
        child: Icon(icon, size: 24),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: Color(0xFF121212),
      appBar: AppBar(
        title: Text('Piano', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 20),
            Text(
              'Cargando piano...',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Scaffold(
      backgroundColor: Color(0xFF121212),
      appBar: AppBar(
        title: Text('Piano', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: Colors.red, size: 64),
            SizedBox(height: 20),
            Text(
              'Error cargando piano',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            SizedBox(height: 10),
            Text(
              controller.errorMessage ?? 'Error desconocido',
              style: TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),

          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    if (controller.isLoading) {
      return _buildLoadingScreen();
    }

    if (controller.errorMessage != null) {
      return _buildErrorScreen();
    }

    final whiteKeys = controller.getTeclasParaOctavas(currentOctave, currentOctave + 1)
        .where((key) => !key.esNegra)
        .toList();
    final blackKeys = controller.getTeclasParaOctavas(currentOctave, currentOctave + 1)
        .where((key) => key.esNegra)
        .toList();

    final screenWidth = MediaQuery.of(context).size.width;
    final whiteKeyCount = whiteKeys.length;
    final whiteKeyWidth = screenWidth / whiteKeyCount;
    final blackKeyWidth = whiteKeyWidth * 0.6;

    final rango = controller.model?.getRangoOctavas();
    final canScrollLeft = rango != null && currentOctave > rango['min']!;
    final canScrollRight = rango != null && currentOctave < rango['max']! - 1;

    return Scaffold(
      backgroundColor: Color(0xFF121212),
      appBar: AppBar(
        title: Text('Piano', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        
      ),
      body: Stack(
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: whiteKeyHeight + 20,
              width: screenWidth,
              child: Stack(
                children: [

                  ...whiteKeys.asMap().entries.map((entry) {
                    int index = entry.key;
                    var key = entry.value;
                    return _buildWhiteKey(key, index * whiteKeyWidth, whiteKeyWidth);
                  }).toList(),
                  ...blackKeys.map((key) {
                    // Calcular posición basada en whiteIndex
                    final whiteIndex = key.whiteIndex ?? 0;
                    final octaveOffset = (key.octava - currentOctave) * 7;
                    final left = (octaveOffset + whiteIndex + 1) * whiteKeyWidth - blackKeyWidth / 2;
                    return _buildBlackKey(key, left, blackKeyWidth);
                  }).toList(),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            bottom: whiteKeyHeight / 2 - 25,
            child: _navButton(
              Icons.chevron_left,
              () => _solicitarCambioOctava(-1),
              canScrollLeft,
            ),
          ),
          Positioned(
            right: 16,
            bottom: whiteKeyHeight / 2 - 25,
            child: _navButton(
              Icons.chevron_right,
              () => _solicitarCambioOctava(1),
              canScrollRight,
            ),
          ),
          Positioned(
            top: 60,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Octava $currentOctave-${currentOctave + 1}',
                style: TextStyle(fontSize: 18, color: Colors.white, fontFamily: 'monospace'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
