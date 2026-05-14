/// Composition of HikeKit layer styles into a MapLibre style JSON.
library;

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:hikekit/src/domain/entities/tile_map.dart';

const _hikeKitBaseStylePath = "assets/base_maplibre_style.json";

/// Composes renderable MapLibre style JSON from a list of
/// [HikeKitMapLayer] and the app base map style.
Future<String> composeMapLibreStyle(List<HikeKitMapLayer> mapLayers) async {
  final baseStyle =
      jsonDecode(await rootBundle.loadString(_hikeKitBaseStylePath))
          as Map<String, dynamic>;

  assert(baseStyle.containsKey("layers") && baseStyle["layers"] is List);
  assert(baseStyle.containsKey("sources") && baseStyle["sources"] is Map);
  assert(baseStyle.containsKey("sprite") && baseStyle["sprite"] is List);

  var style = baseStyle;

  for (final layer in mapLayers) {
    style["layers"].addAll(layer.style.mapLibreLayers);
    style["sources"].addAll(layer.style.mapLibreSources.unlockView);
    style["sprite"].addAll(layer.style.mapLibreSprites);
  }

  return jsonEncode(style);
}
