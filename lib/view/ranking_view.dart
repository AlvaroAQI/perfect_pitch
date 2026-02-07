import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/ranking_controller.dart';

class RankingView extends StatefulWidget {
  @override
  _RankingViewState createState() => _RankingViewState();
}

class _RankingViewState extends State<RankingView> {
  @override
  void initState() {
    super.initState();

    // Cargar el ranking automáticamente cuando se abre la vista
    Future.microtask(() {
      Provider.of<RankingController>(context, listen: false).loadRanking();
    });
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = const Color(0xFF2C2C2C);
    final cardColor = const Color(0xFF3D3D3D);
    final textColor = Colors.white70;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        title: const Text(
          'Ranking',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<RankingController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }

          if (controller.error != null) {
            return Center(
              child: Text(
                'Error: ${controller.error}',
                style: TextStyle(color: Colors.redAccent),
              ),
            );
          }

          final rankings = controller.rankings;
          if (rankings == null || rankings.isEmpty) {
            return const Center(
              child: Text(
                'No hay datos',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: rankings.length,
            itemBuilder: (context, index) {
              final r = rankings[index];
              return Card(
                color: cardColor,
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.grey[700],
                    child: Text(
                      '#${r.position}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    r.user,
                    style: TextStyle(color: textColor, fontSize: 16),
                  ),
                  trailing: Text(
                    '${r.score} pts',
                    style: TextStyle(color: textColor, fontSize: 16),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.grey[800],
        onPressed: () {
          Provider.of<RankingController>(context, listen: false).loadRanking();
        },
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }
}