import 'package:flutter/material.dart';
import 'package:transportes/models/bus.dart';
import 'package:transportes/services/bus_service.dart';

class BusProvider extends ChangeNotifier {
  List<Bus> buses = [];
  bool loading = false;
  String error = '';

  final BusService busService = BusService();

  Future<void> loadAll() async {
    loading = true;
    error = '';
    notifyListeners();
    try {
      buses = await busService.all();
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> save(Bus bus) async {
    await busService.save(bus);
    await loadAll();
  }

  Future<void> edit(int id, Bus bus) async {
    await busService.edit(id, bus);
    await loadAll();
  }

  Bus getById(int id) => buses.firstWhere((b) => b.id == id);

  Future<void> delete(int id) async {
    await busService.delete(id);
    await loadAll();
  }
}
