import 'package:flutter/material.dart';
import '../models/agent.dart';
import '../services/local_database_service.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class AgentDetailsScreen extends StatefulWidget {
  final Agent agent;

  const AgentDetailsScreen({super.key, required this.agent});

  @override
  State<AgentDetailsScreen> createState() => _AgentDetailsScreenState();
}

class _AgentDetailsScreenState extends State<AgentDetailsScreen> {
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.agent.isFavorite;
    try {
      FirebaseAnalytics.instance.logEvent(
        name: 'view_agent_details',
        parameters: {'agent_name': widget.agent.displayName},
      );
    } catch (_) {}
  }

  void _toggleFavorite() async {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    widget.agent.isFavorite = _isFavorite;
    await LocalDatabaseService.updateAgent(widget.agent);

    try {
      await FirebaseAnalytics.instance.logEvent(
        name: 'add_to_favorites',
        parameters: {
          'agent_name': widget.agent.displayName,
          'status': _isFavorite.toString(),
        },
      );
    } catch (_) {}

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isFavorite ? 'Dodano do ulubionych' : 'Usunięto z ulubionych'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.agent.displayName),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.agent.fullPortrait != null)
              Hero(
                tag: 'agent_${widget.agent.uuid}',
                child: Image.network(
                  widget.agent.fullPortrait!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 300,
                  alignment: Alignment.topCenter,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 300,
                    child: Center(child: Icon(Icons.broken_image, size: 64)),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Opis', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(widget.agent.description, style: const TextStyle(fontSize: 16, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
