import 'dart:collection';

import 'package:hikekit/src/domain/entities/tile_map.dart';
import 'package:hikekit/src/domain/entities/uuid.dart';

/// Repository contract for tile maps and reusable map layers.
///
/// Provides API for storing and fetching [TileMap] and [HikeKitMapLayer] objects.
abstract interface class TileMapRepositoryInterface {
  /// The native base app map.
  TileMap get nativeMap;

  /// All none native maps keyed by their repository id.
  ///
  /// This includes maps provided by external extensions and custom user configuration.
  UnmodifiableMapView<Uuid, TileMap> get customMaps;

  /// All known reusable map layers keyed by their repository id.
  ///
  /// These layers may be used by one or more [TileMap] definitions or exposed
  /// independently by the app's layer selection UI. This includes both layers from
  /// the native map, and form external extensions.
  UnmodifiableMapView<Uuid, HikeKitMapLayer> get mapLayers;

  /// Adds [tileMap] to the repository and returns its assigned id.
  Uuid addTileMap(TileMap tileMap);

  /// Removes the tile map matching [tileMap].
  void removeTileMapByObject(TileMap tileMap);

  /// Removes the tile map identified by [tileMapUuid].
  void removeTileMapByUid(Uuid tileMapUuid);

  /// Adds [mapLayer] to the repository and returns its assigned id.
  Uuid addMapLayer(HikeKitMapLayer mapLayer);

  /// Removes the map layer matching [mapLayer].
  void removeMapLayerByObject(HikeKitMapLayer mapLayer);

  /// Removes the map layer identified by [mapLayerUuid].
  void removeMapLayerByUid(Uuid mapLayerUuid);
}
