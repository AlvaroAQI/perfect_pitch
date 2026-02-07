import 'package:flutter/foundation.dart';
import '../model/ranking_model.dart';

class RankingController extends ChangeNotifier {
  final RankingModel model = RankingModel();

  

  List<Ranking>? _rankings;
  List<Ranking>? get rankings => _rankings;

  String? _error;
  String? get error => _error;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadRanking() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _rankings = await model.fetchRanking();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}
