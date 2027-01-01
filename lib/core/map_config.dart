import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';


class MapConfig {
  MapConfig._();

  static const String mapboxAccessToken = String.fromEnvironment(
    'MAPBOX_ACCESS_TOKEN',
    defaultValue: '',
  );

  static bool get hasMapToken => mapboxAccessToken.trim().isNotEmpty;

  static const String styleUri = MapboxStyles.LIGHT;
}
