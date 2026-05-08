import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/god.dart';

class GodRepository {
  Future<List<God>> loadGods() async {
    final raw = await rootBundle.loadString('data/god_prompts.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.entries
        .map((entry) => God.fromJson(entry.key, entry.value as Map<String, dynamic>))
        .toList();
  }

  Future<God> loadGod(String id) async {
    final gods = await loadGods();
    return gods.firstWhere((god) => god.id == id, orElse: () => gods.first);
  }
}
