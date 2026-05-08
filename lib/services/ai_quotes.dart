import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/daily_blessing.dart';
import '../models/god.dart';
import 'god_images.dart';
import 'local_store.dart';

class AiQuotesService {
  AiQuotesService({
    GodImagesService? images,
    LocalStore? store,
  })  : _images = images ?? GodImagesService(),
        _store = store ?? LocalStore();

  final GodImagesService _images;
  final LocalStore _store;

  Future<DailyBlessing> dailyBlessing(God god, {bool forceRefresh = false}) async {
    final cached = await _store.getCachedBlessing(god.id);
    if (!forceRefresh && cached != null && _isToday(cached.generatedAt)) {
      return cached;
    }

    final imageUrl = await _images.imageFor(god);
    final generated = await _generateWithOpenAi(god, imageUrl) ?? _fallback(god, imageUrl);
    await _store.saveBlessing(god.id, generated);
    return generated;
  }

  bool _isToday(DateTime value) {
    final now = DateTime.now();
    return value.year == now.year && value.month == now.month && value.day == now.day;
  }

  Future<DailyBlessing?> _generateWithOpenAi(God god, String imageUrl) async {
    final key = dotenv.env['OPENAI_KEY'] ?? '';
    if (key.isEmpty) return null;

    final serpKey = dotenv.env['SERPAPI_KEY'] ?? dotenv.env['SKEPAPI_KEY'] ?? '';
    final serpContext = await _serpContext(god, serpKey);
    final prompt = '''
Create a fresh daily devotional card for ${god.name}.
Religion: ${god.religion}
Mantra: ${god.mantra}
Fresh internet context: $serpContext
Requested prompt: ${god.prompt}
Story prompt: ${god.storyPrompt}

Return compact valid JSON only:
{
  "title": "emoji + short title",
  "quoteHindi": "one Hindi line",
  "quoteEnglish": "one English line",
  "story": "2 short sentences, respectful and motivational"
}
''';

    try {
      final response = await http
          .post(
            Uri.https('api.openai.com', '/v1/chat/completions'),
            headers: {
              'Authorization': 'Bearer $key',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': 'gpt-4o',
              'temperature': 0.8,
              'messages': [
                {
                  'role': 'system',
                  'content':
                      'You write respectful daily religious blessings for Indian users in Hindi and English. Avoid claims of official doctrine and keep the tone peaceful.',
                },
                {'role': 'user', 'content': prompt},
              ],
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = decoded['choices'] as List<dynamic>;
      final content = ((choices.first as Map<String, dynamic>)['message']
          as Map<String, dynamic>)['content'] as String;
      final clean = content.replaceAll('```json', '').replaceAll('```', '').trim();
      final json = jsonDecode(clean) as Map<String, dynamic>;
      return DailyBlessing(
        title: json['title'] as String? ?? '${god.emoji} ${god.name} Blessing',
        quoteHindi: json['quoteHindi'] as String? ?? '${god.mantra} - आज शांति आपके साथ रहे।',
        quoteEnglish:
            json['quoteEnglish'] as String? ?? '${god.mantra} - Peace eternal.',
        story: json['story'] as String? ??
            'Begin today with faith, gratitude, and kindness. Let every action become a quiet prayer.',
        imageUrl: imageUrl,
        generatedAt: DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<String> _serpContext(God god, String key) async {
    if (key.isEmpty) return 'No SerpAPI key configured yet.';
    try {
      final response = await http.get(Uri.https('serpapi.com', '/search.json', {
        'engine': 'google',
        'q': god.prompt,
        'location': 'India',
        'api_key': key,
      })).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return 'Search unavailable.';
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final organic = (json['organic_results'] as List<dynamic>?) ?? [];
      return organic.take(3).map((item) {
        final map = item as Map<String, dynamic>;
        return '${map['title'] ?? ''}: ${map['snippet'] ?? ''}';
      }).join('\n');
    } catch (_) {
      return 'Search unavailable.';
    }
  }

  DailyBlessing _fallback(God god, String imageUrl) {
    return DailyBlessing(
      title: '${god.emoji} ${god.name} Daily Blessing',
      quoteHindi: '${god.mantra} - आज आपका मन शांत और प्रकाशमय रहे।',
      quoteEnglish: '${god.mantra} - Peace eternal, courage within, grace around you.',
      story:
          'Take one mindful breath and offer your work with love. A steady heart turns an ordinary day into prayer.',
      imageUrl: imageUrl,
      generatedAt: DateTime.now(),
    );
  }
}
