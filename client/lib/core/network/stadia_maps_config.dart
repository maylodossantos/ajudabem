import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract final class StadiaMapsConfig {
  static const _tileUrl =
      'https://tiles.stadiamaps.com/tiles/alidade_smooth/{z}/{x}/{y}.png';
  static String _apiKey = const String.fromEnvironment('STADIA_MAPS_API_KEY');

  static Future<void> load() async {
    if (_apiKey.isNotEmpty) return;

    try {
      _apiKey = (await rootBundle.loadString(
        'assets/maps/stadia_maps_key.local',
      )).trim();
    } on FlutterError {
      // Without a local key the web client can use Stadia domain authentication.
    }
  }

  static String get tileUrlTemplate => _apiKey.isEmpty
      ? _tileUrl
      : '$_tileUrl?api_key=${Uri.encodeQueryComponent(_apiKey)}';
}
