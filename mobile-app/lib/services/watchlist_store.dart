import 'package:shared_preferences/shared_preferences.dart';

class WatchlistStore {
  WatchlistStore._internal();
  static final WatchlistStore instance = WatchlistStore._internal();

  SharedPreferences? _prefs;
  List<String> symbols = ['AAPL', 'TSLA', 'SAP'];

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    final saved = _prefs!.getStringList('watchlist');
    if (saved != null) {
      symbols = saved;
    } else {
      await _save();
    }
  }

  Future<void> _save() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setStringList('watchlist', symbols);
  }

  bool contains(String symbol) => symbols.contains(symbol);

  void add(String symbol) {
    if (!symbols.contains(symbol)) {
      symbols.add(symbol);
      _save();
    }
  }

  void remove(String symbol) {
    symbols.remove(symbol);
    _save();
  }
}
