import 'dart:collection';

import 'package:hikekit/src/domain/entities/tile_map.dart';
import 'package:hikekit/src/domain/entities/uuid.dart';
import 'package:hikekit/src/domain/repositories/tile_map.dart';

// TODO - add detailed description on the map sources, and image.
const _theHikeKitMap = TileMap(
  name: "The HikeKit Map",
  isFromExternalExtension: false,
  sourceName: "HikeKit",
  shortDescription: "Topological map built upon OpenStreetMaps data.",
  detailedDescription: "This is the app native map",
  layers: [],
);

class TileMapRepository implements TileMapRepositoryInterface {
  TileMapRepository();

  //final TileMap _defaultNativeMap;
  // TODO - pull from storage
  final Map<Uuid, TileMap> _tileMaps = {Uuid(): _theHikeKitMap};
  final Map<Uuid, HikeKitMapLayer> _mapLayers = {};

  @override
  Uuid addTileMap(TileMap tileMap) {
    final layerId = Uuid();
    _tileMaps[layerId] = tileMap;

    return layerId;
  }

  @override
  Uuid addMapLayer(HikeKitMapLayer mapLayer) {
    final mapId = Uuid();
    _mapLayers[mapId] = mapLayer;

    return mapId;
  }

  @override
  void removeMapLayerByObject(HikeKitMapLayer mapLayer) {
    _mapLayers.removeWhere((key, value) => value == mapLayer);
  }

  @override
  void removeMapLayerByUid(Uuid mapLayerUuid) {
    _mapLayers.remove(mapLayerUuid);
  }

  @override
  void removeTileMapByObject(TileMap tileMap) {
    _tileMaps.removeWhere((key, value) => value == tileMap);
  }

  @override
  void removeTileMapByUid(Uuid tileMapUuid) {
    _tileMaps.remove(tileMapUuid);
  }

  @override
  UnmodifiableMapView<Uuid, TileMap> get customMaps =>
      UnmodifiableMapView(_tileMaps);

  @override
  UnmodifiableMapView<Uuid, HikeKitMapLayer> get mapLayers =>
      UnmodifiableMapView(_mapLayers);

  @override
  TileMap get nativeMap => _theHikeKitMap;
}
