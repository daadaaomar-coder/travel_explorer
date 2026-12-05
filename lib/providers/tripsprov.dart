import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trip.dart';

class TripsProvider extends ChangeNotifier {
  final List<Trip> _trips = [];

  List<Trip> get trips => _trips;

  void addTrip(Trip trip) {
    _trips.add(trip);
    _saveTrips();
    notifyListeners();
  }

  void removeTrip(Trip trip) {
    _trips.remove(trip);
    _saveTrips();
    notifyListeners();
  }

  Future<void> loadTrips() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('trips') ?? [];
    _trips.clear();
    for (final text in saved) {
      _trips.add(Trip.fromJson(jsonDecode(text)));
    }
    notifyListeners();
  }

  Future<void> _saveTrips() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _trips.map((t) => jsonEncode(t.toJson())).toList();
    await prefs.setStringList('trips', list);
  }
}