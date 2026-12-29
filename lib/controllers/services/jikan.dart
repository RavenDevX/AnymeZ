import 'dart:convert';
import 'package:anymex/utils/logger.dart';
import 'package:http/http.dart' as http;

class JikanService {
  // Public api.jikan.moe shut down on Oct 1, 2026; Tenrai is Jikan v4-compatible.
  static const String apiUrl = "https://api.tenrai.org/v1";

  static Future<Map<String, dynamic>?> _getJson(Uri uri) async {
    for (int attempt = 0; attempt < 3; attempt++) {
      final response = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      if (response.statusCode == 429 && attempt < 2) {
        final retryAfterSec = int.tryParse(response.headers['retry-after'] ?? '');
        final delayMs = retryAfterSec != null && retryAfterSec > 0
            ? (retryAfterSec * 1000).clamp(500, 3000)
            : 1100;
        await Future.delayed(Duration(milliseconds: delayMs));
        continue;
      }
      Logger.w('Tenrai/Jikan request failed (${response.statusCode}): $uri');
      return null;
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> fetchTop(
    String mediaPath, {
    Map<String, String>? queryParams,
  }) async {
    try {
      final uri = Uri.parse('$apiUrl/$mediaPath').replace(
        queryParameters: queryParams,
      );
      final json = await _getJson(uri);
      final data = json?['data'] as List<dynamic>?;
      if (data == null) return [];
      return data.whereType<Map<String, dynamic>>().toList();
    } catch (e) {
      Logger.w('Tenrai/Jikan fetchTop failed ($mediaPath): $e');
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> search(
    String query, {
    required bool isManga,
    int page = 1,
    bool nsfw = false,
  }) async {
    try {
      final type = isManga ? 'manga' : 'anime';
      final params = <String, String>{
        'q': query,
        'page': page.toString(),
        'limit': '25',
        if (!nsfw) 'sfw': 'true',
      };
      final uri = Uri.parse('$apiUrl/$type').replace(queryParameters: params);
      final json = await _getJson(uri);
      final data = json?['data'] as List<dynamic>?;
      if (data == null) return [];
      return data.whereType<Map<String, dynamic>>().toList();
    } catch (e) {
      Logger.w('Tenrai/Jikan search failed ($query): $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> fetchDetails(
    String malId, {
    required bool isManga,
  }) async {
    try {
      final type = isManga ? 'manga' : 'anime';
      final json = await _getJson(Uri.parse('$apiUrl/$type/$malId/full'));
      return json?['data'] as Map<String, dynamic>?;
    } catch (e) {
      Logger.w('Tenrai/Jikan fetchDetails failed ($malId): $e');
      return null;
    }
  }

  static Future<Map<String, bool>> getFillerEpisodes(String? malId) async {
    if (malId == null) return {};

    final Map<String, bool> fillerMap = {};
    int page = 1;
    bool hasNextPage = true;

    try {
      while (hasNextPage) {
        final json = await _getJson(
          Uri.parse('$apiUrl/anime/$malId/episodes?page=$page'),
        );
        if (json == null) break;

        final data = json['data'] as List<dynamic>? ?? const [];
        final pagination = json['pagination'];

        if (data.isEmpty) break;

        for (var item in data) {
          final epNum = item['mal_id'].toString();
          final isFiller = item['filler'] as bool? ?? false;
          if (isFiller) {
            fillerMap[epNum] = true;
          }
        }

        hasNextPage = pagination?['has_next_page'] ?? false;
        page++;

        await Future.delayed(const Duration(milliseconds: 350));
      }
    } catch (e) {
      Logger.w('Tenrai/Jikan getFillerEpisodes failed ($malId): $e');
    }

    return fillerMap;
  }
}
