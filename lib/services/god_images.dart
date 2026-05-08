import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/god.dart';

class GodImagesService {
  Future<String> imageFor(God god) async {
    final serpApiKey = dotenv.env['SERPAPI_KEY'] ?? dotenv.env['SKEPAPI_KEY'] ?? '';
    if (serpApiKey.isNotEmpty) {
      final uri = Uri.https('serpapi.com', '/search.json', {
        'engine': 'google_images',
        'q': god.imageQuery,
        'location': 'India',
        'api_key': serpApiKey,
        'safe': 'active',
      });

      try {
        final response = await http.get(uri).timeout(const Duration(seconds: 12));
        if (response.statusCode == 200) {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          final images = (json['images_results'] as List<dynamic>?) ?? [];
          for (final item in images) {
            final map = item as Map<String, dynamic>;
            final original = map['original'] as String?;
            final thumbnail = map['thumbnail'] as String?;
            final candidate = original ?? thumbnail;
            if (candidate != null && candidate.startsWith('http')) {
              return candidate;
            }
          }
        }
      } catch (_) {
        // Keep the app usable when the API key/network is not available.
      }
    }

    final query = Uri.encodeComponent('${god.name} ${god.religion} devotional art');
    return 'https://source.unsplash.com/900x1200/?$query';
  }
}
