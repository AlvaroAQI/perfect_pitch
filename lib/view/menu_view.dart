import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import '../controller/menu_controller.dart';
import '../controller/metronome_controller.dart';
import '../view/metronome_view.dart';
import '../view/ranking_view.dart';
import '../controller/ranking_controller.dart';
import '../view/login_view.dart';
import 'package:provider/provider.dart';



class MenuScreen extends StatefulWidget {


  const MenuScreen();
  @override
  _MenuScreenState createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final List<String> herramientas = ['Piano', 'Metrónomo'];
  final List<String> ejercicios = ['Acorde', 'Intervalo', 'Progresión', 'Arpegio'];

  String? herramientaSeleccionada;
  String? ejercicioSeleccionado;

  late MenuControllerApp _menuController;

  @override
  void initState() {
    super.initState();
    _menuController = MenuControllerApp();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
  decoration: const BoxDecoration(
    gradient: LinearGradient(
      colors: [Color(0xFF121212), Color(0xFF1A1A1A)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
  ),
  child: Stack(
    children: [
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 50),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'PerfectPitch',
                style: GoogleFonts.robotoMono(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 40),
              Wrap(
                spacing: 24,
                runSpacing: 24,
                alignment: WrapAlignment.center,
                children: [
                  SizedBox(
                    width: 220,
                    child: _buildDropdownCard(
                      title: 'Herramienta',
                      value: herramientaSeleccionada,
                      items: herramientas,
                      icon: Icons.music_note,
                      onChanged: (value) {
                        setState(() {
                          herramientaSeleccionada = value;
                        });
                        _menuController.HerramientaMusical(context, value!);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: _buildDropdownCard(
                      title: 'Ejercicio',
                      value: ejercicioSeleccionado,
                      items: ejercicios,
                      icon: Icons.school,
                      onChanged: (value) {
                        setState(() {
                          ejercicioSeleccionado = value;
                        });
                        _menuController.EjercicioMusical(context, value!);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      Positioned(
        top: 40,
        left: 16,
        right: 16, // para permitir expansión hasta el borde derecho
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.account_circle_outlined, color: Colors.white),
                  onPressed: () {
                    _menuController.friendList(context);
                  },
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.addchart_outlined, color: Colors.white),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChangeNotifierProvider(
                          create: (_) => RankingController(),
                          child: RankingView(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              tooltip: 'Cerrar sesión',
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: const Color(0xFF2C2C2C),
                    title: const Text('Cerrar sesión', style: TextStyle(color: Colors.white)),
                    content: const Text(
                      '¿Estás seguro de que deseas cerrar sesión?',
                      style: TextStyle(color: Colors.white70),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Cerrar sesión', style: TextStyle(color: Colors.redAccent)),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  // Lógica opcional de logout (por ejemplo, FirebaseAuth.instance.signOut())
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => LoginScreen()),
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    ],
  ),
),

    );
  }

  Widget _buildDropdownCard({
    required String title,
    required String? value,
    required List<String> items,
    required IconData icon,
    required void Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white70, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.robotoMono(
                  color: Colors.white70,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonHideUnderline(
            child: DropdownButton2<String>(
              isExpanded: true,
              hint: const Text('Seleccionar', style: TextStyle(color: Colors.white38)),
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: const TextStyle(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              value: value,
              onChanged: onChanged,
              buttonStyleData: ButtonStyleData(
                height: 48,
                decoration: BoxDecoration(
                  color: Color(0xFF2C2C2C),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              dropdownStyleData: DropdownStyleData(
                maxHeight: 200,
                decoration: BoxDecoration(
                  color: Color(0xFF2C2C2C),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              iconStyleData: const IconStyleData(
                icon: Icon(Icons.arrow_drop_down, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}