import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/agent.dart';

class ValorantApiService {
  static const String baseUrl = 'https://valorant-api.com/v1';

  static Future<List<Agent>> getAgents() async {
    final response = await http.get(Uri.parse('$baseUrl/agents?isPlayableCharacter=true'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List agentsJson = data['data'];
      return agentsJson.map((json) => Agent.fromJson(json)).toList();
    } else {
      throw Exception('Nie udało się pobrać danych o postaciach (błąd ${response.statusCode})');
    }
  }

  static Future<Agent> getAgentDetails(String uuid) async {
    final response = await http.get(Uri.parse('$baseUrl/agents/$uuid'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Agent.fromJson(data['data']);
    } else {
      throw Exception('Nie udało się pobrać szczegółów postaci (błąd ${response.statusCode})');
    }
  }
}
