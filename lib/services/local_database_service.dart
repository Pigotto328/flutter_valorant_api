import 'package:hive_ce_flutter/hive_flutter.dart';
import '../models/agent.dart';

class LocalDatabaseService {
  static const String _boxName = 'agentsBox';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_boxName);
  }

  static Future<void> saveAgents(List<Agent> agents) async {
    final box = Hive.box(_boxName);
    
    // Zachowujemy status ulubionych przy nadpisywaniu z API
    final existingAgents = getAgents();
    final favoriteUuids = existingAgents.where((a) => a.isFavorite).map((a) => a.uuid).toSet();

    await box.clear();
    
    for (var i = 0; i < agents.length; i++) {
      final agent = agents[i];
      if (favoriteUuids.contains(agent.uuid)) {
        agent.isFavorite = true;
      }
      await box.put(i, agent.toMap());
    }
  }

  static List<Agent> getAgents() {
    final box = Hive.box(_boxName);
    final List<Agent> agents = [];
    
    for (var i = 0; i < box.length; i++) {
      final data = box.getAt(i);
      if (data != null) {
        agents.add(Agent.fromMap(data));
      }
    }
    
    return agents;
  }

  static bool isEmpty() {
    return Hive.box(_boxName).isEmpty;
  }

  static Future<void> updateAgent(Agent agent) async {
    final box = Hive.box(_boxName);
    for (var i = 0; i < box.length; i++) {
      final data = box.getAt(i);
      if (data != null && data['uuid'] == agent.uuid) {
        await box.putAt(i, agent.toMap());
        break;
      }
    }
  }
}
