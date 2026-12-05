import 'package:flutter/foundation.dart';
import '../models/country.dart';
import '../services/countryserv.dart';

class CountryProvider extends ChangeNotifier {
  final CountryService _service = CountryService();

  List<Country> _countries = [];   // private state
  bool _isLoading = false;
  String? _error;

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
}