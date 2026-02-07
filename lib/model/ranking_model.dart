import 'dart:convert';
import 'package:http/http.dart' as http;

class Ranking {
  final int position;
  final String user;
  final int score;

  Ranking({
    required this.position,
    required this.user,
    required this.score,
  });

  factory Ranking.fromJson(Map<String, dynamic> json) {
    return Ranking(
      position: json['position'],
      user: json['user'],
      score: json['score'],
    );
  }
}

class RankingModel {
  Future<List<Ranking>> fetchRanking() async {
    final uri = Uri.parse('http://10.0.2.2:5000/api/ranking');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((e) => Ranking.fromJson(e)).toList();
    } else {
      throw Exception('Error al obtener el ranking');
    }
  }
}
