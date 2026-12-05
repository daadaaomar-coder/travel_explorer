import 'package:flutter/foundation.dart';
import '../models/country.dart';
import '../services/countryserv.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CountryProvider extends ChangeNotifier {
  final CountryService _service = CountryService();

  List<Country> _countries = [];   // private state
  bool _isLoading = false;
  String? _error;
  String _search = '';
  String _region = 'All';
  String _sortBy = 'name';

  String get region => _region;
  String get sortBy => _sortBy;

  // Liste des régions, prise directement dans les données
  List<String> get regions =>
      ['All', ..._countries.map((c) => c.region).toSet()];

  // La liste affichée : recherche + filtre + tri
  List<Country> get filteredCountries {
    List<Country> list = _countries
        .where((c) => c.name.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    if (_region != 'All') {
      list = list.where((c) => c.region == _region).toList();
    }

    if (_sortBy == 'name') {
      list.sort((a, b) => a.name.compareTo(b.name));
    } else {
      list.sort((a, b) => b.population.compareTo(a.population));
    }

    return list;
  }

  void setSearch(String value) {
    _search = value;
    notifyListeners();
  }

  void setRegion(String value) {
    _region = value;
    notifyListeners();
  }

  void setSortBy(String value) {
    _sortBy = value;
    notifyListeners();
  }

  List<Country> get countries => _countries;   // public, read-only
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCountries() async {
    _isLoading = true;
    _error = null;
    notifyListeners();               // → afficher le chargement

    try {
      _countries = await _service.fetchCountries();
    } catch (e) {
      _error = e.toString();         // pas d'internet, clé invalide, quota...
    }

    _isLoading = false;
    notifyListeners();               // → afficher la liste ou l'erreur
  }
    // ----- Favoris -----
  final Set<String> _favorites = {};

  int get favoritesCount => _favorites.length;

  bool isFavorite(String name) => _favorites.contains(name);

  List<Country> get favoriteCountries =>
      _countries.where((c) => _favorites.contains(c.name)).toList();

  void toggleFavorite(String name) {
    if (_favorites.contains(name)) {
      _favorites.remove(name);
    } else {
      _favorites.add(name);
    }
    _saveFavorites();
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    _favorites.addAll(prefs.getStringList('favorites') ?? []);
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favorites.toList());
  }
}