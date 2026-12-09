import 'package:flutter/material.dart';

import '../database/plant_database.dart';
import '../models/plant.dart';
import '../models/care.dart';

class PlantProvider extends ChangeNotifier {
  final PlantDatabase _database = PlantDatabase.instance;

  List<Plant> _plants = [];
  List<Care> _cares = [];

  bool isLoading = false;
  String? error;

  List<Plant> get plants => _plants;
  List<Care> get cares => _cares;

  Future<void> loadPlants() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final result = await _database.getPlants();
      _plants = result.map((e) => Plant.fromMap(e)).toList();
    } catch (e) {
      error = 'Gagal memuat tanaman: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addPlant(Plant plant) async {
    await _database.insertPlant(plant.toMap());
    await loadPlants();
  }

  Future<void> editPlant(Plant plant) async {
    await _database.updatePlant(plant.toMap());
    await loadPlants();
  }

  Future<void> removePlant(int id) async {
    await _database.deletePlant(id);
    await loadPlants();
  }

  Future<void> loadCares() async {
    final db = await _database.database;

    final result = await db.query('care', orderBy: 'id DESC');

    _cares = result.map((e) => Care.fromMap(e)).toList();

    notifyListeners();
  }

  Future<void> addCare(Care care) async {
    final db = await _database.database;

    await db.insert('care', care.toMap());

    await loadCares();
  }

  Future<void> deleteCare(int id) async {
    final db = await _database.database;

    await db.delete('care', where: 'id = ?', whereArgs: [id]);

    await loadCares();
  }
}
