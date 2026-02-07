import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/metronome_controller.dart';

class VistaMetronomo extends StatefulWidget {
  final ControladorMetronomo controller;

  const VistaMetronomo({Key? key, required this.controller}) : super(key: key);

  @override
  VistaMetronomoState createState() => VistaMetronomoState();
}

class VistaMetronomoState extends State<VistaMetronomo>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late ControladorMetronomo controlador;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool isFlashing = false;
  Timer? timerVisual;
  int ultimoBPM = 0;
  bool _audioPreloaded = false;
  bool _wasPlayingBeforeBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controlador = widget.controller;

    _pulseController = AnimationController(
      duration: Duration(milliseconds: 100),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.elasticOut),
    );

    ultimoBPM = controlador.metronomo.bpm;
    _preloadAudio();
  }

  Future<void> _preloadAudio() async {
    try {
      await controlador.precargar_audio();
      if (mounted) {
        setState(() {
          _audioPreloaded = true;
        });
      }
    } catch (e) {
      _showAudioError('Error al cargar el audio del metrónomo');
    }
  }

  void _showAudioError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    timerVisual?.cancel();
    if (controlador.metronomo.estado) {
      controlador.solicitar_pausar();
    }
    super.dispose();
  }

  void _startVisualTimer() {
    timerVisual?.cancel();
    int interval = (60000 / controlador.metronomo.bpm).round();
    timerVisual = Timer.periodic(Duration(milliseconds: interval), (timer) {
      if (mounted && controlador.metronomo.estado) {
        _visualTick();
      }
    });
  }

  void _visualTick() {
    if (!mounted) return;

    _pulseController.forward().then((_) {
      if (mounted) _pulseController.reverse();
    });

    setState(() {
      isFlashing = true;
    });

    Future.delayed(Duration(milliseconds: 100), () {
      if (mounted) {
        setState(() {
          isFlashing = false;
        });
      }
    });
  }

  void _handlePlayButton() async {
    if (!_audioPreloaded) {
      _showAudioError('Esperando que se cargue el audio...');
      return;
    }
    try {
      controlador.solicitar_reproducir();
      setState(() {});
    } catch (e) {
      _showAudioError('Error al iniciar el metrónomo');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    if (controlador.metronomo.estado) {
      if (ultimoBPM != controlador.metronomo.bpm) {
        ultimoBPM = controlador.metronomo.bpm;
        _startVisualTimer();
      } else if (timerVisual == null || !timerVisual!.isActive) {
        _startVisualTimer();
      }
    } else {
      timerVisual?.cancel();
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF121212), Color(0xFF1A1A1A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Metrónomo',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.robotoMono(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!_audioPreloaded)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                    ),
                  ),
                Expanded(
                  child: isLandscape
                      ? Row(
                          children: [
                            Expanded(child: _buildAnimatedCircle()),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildBPMControls(),
                                  const SizedBox(height: 30),
                                  _buildPlayPauseButtons(),
                                ],
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildAnimatedCircle(),
                            const SizedBox(height: 50),
                            _buildBPMControls(),
                            const SizedBox(height: 50),
                            _buildPlayPauseButtons(),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedCircle() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isFlashing
                  ? Colors.white.withOpacity(0.9)
                  : Color(0xFF2C2C2C),
              border: Border.all(
                color: controlador.metronomo.estado
                    ? Colors.green
                    : Colors.white24,
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color:
                      (controlador.metronomo.estado
                              ? Colors.green
                              : Colors.white24)
                          .withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${controlador.metronomo.bpm}',
                    style: GoogleFonts.robotoMono(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: isFlashing ? Colors.black : Colors.white,
                    ),
                  ),
                  Text(
                    'BPM',
                    style: GoogleFonts.robotoMono(
                      fontSize: 16,
                      color: isFlashing ? Colors.black54 : Colors.white70,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBPMControls() {
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.remove, color: Colors.white, size: 28),
              onPressed: controlador.habilitar_cb_disBPM()
                  ? () {
                      controlador.solicitar_disBPM();
                      setState(() {});
                    }
                  : null,
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2,
                  activeTrackColor: Colors.white,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: Colors.white,
                  overlayColor: Colors.white.withOpacity(0.2),
                ),
                child: Slider(
                  min: 40,
                  max: 200,
                  divisions: 160,
                  value: controlador.metronomo.bpm.toDouble(),
                  onChanged: (value) {
                    setState(() {
                      controlador.metronomo.bpm = value.round();
                      if (controlador.metronomo.estado) {
                        controlador
                          ..solicitar_pausar()
                          ..solicitar_reproducir();
                      }
                    });
                  },
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.add, color: Colors.white, size: 28),
              onPressed: controlador.habilitar_cb_aumBPM()
                  ? () {
                      controlador.solicitar_aumBPM();
                      setState(() {});
                    }
                  : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlayPauseButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildControlButton(
          icon: Icons.play_arrow,
          label: 'Reproducir',
          color: Colors.green,
          onPressed: (controlador.habilitar_cb_reproducir() && _audioPreloaded)
              ? _handlePlayButton
              : null,
        ),
        _buildControlButton(
          icon: Icons.pause,
          label: 'Pausar',
          color: Colors.orange,
          onPressed: controlador.habilitar_cb_pausar()
              ? () {
                  controlador.solicitar_pausar();
                  setState(() {});
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: onPressed != null ? color : Colors.grey,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(35),
              ),
              padding: EdgeInsets.zero,
              elevation: onPressed != null ? 8 : 2,
            ),
            child: Icon(icon, size: 32),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.robotoMono(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }
}
