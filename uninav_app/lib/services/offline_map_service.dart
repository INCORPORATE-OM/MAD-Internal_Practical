import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class OfflineMapService {
  static const String _cacheKey = 'campus_map_tiles';

  Future<void> preCacheCampusTiles(List<String> tileUrls) async {
    final cacheManager = CacheManager(Config(_cacheKey));
    for (final url in tileUrls) {
      await cacheManager.downloadFile(url);
    }
  }
}
