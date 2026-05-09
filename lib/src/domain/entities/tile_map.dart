import 'package:fast_immutable_collections/fast_immutable_collections.dart';

/// Generates a complete MapLibre style JSON document for visible layers.
///
/// The returned string must be a serialized MapLibre style object, not a layer
/// array or a partial style fragment. It is expected to contain the top-level
/// style fields required by MapLibre, such as `version`, `sources`, `layers`,
/// and any app-specific optional style fields such as `sprite`, `glyphs`,
/// `metadata`, `terrain`, or `light`.
///
/// Implementations should build that complete document from the selected
/// logical layers and their MapLibre layer, source, and sprite dependencies.
typedef MapLibreStyleGenerator =
    String Function(List<HikeKitMapLayer> visibleLayers);

/// Represents a complete tile-based map configuration.
///
/// A [TileMap] is the user-facing map definition. It contains descriptive
/// metadata, the logical layers exposed by the app, and the data needed to
/// generate a MapLibre style for those layers.
///
/// This entity intentionally keeps both presentation metadata and MapLibre style
/// generation data together because they are both part of the map interface:
/// the app needs the descriptive fields to let users choose a map, and it needs
/// the raw MapLibre fragments to render the chosen map.
class TileMap {
  const TileMap({
    required this.name,
    required this.isFromExternalExtension,
    required this.sourceName,
    required this.shortDescription,
    required this.detailedDescription,
    this.logoUri,
    required this.layers,
    required this.mapLibreStyleGenerator,
  });

  /// Human-readable name of the map.
  final String name;

  /// Whether the map was added by an external extension.
  final bool isFromExternalExtension;

  /// The name of the app-native source or external extension that the map
  /// belongs to.
  final String sourceName;

  /// Short user-facing description of the map.
  ///
  /// Suitable for compact UI elements such as cards, lists, or previews.
  final String shortDescription;

  /// Detailed user-facing description of the map.
  ///
  /// Suitable for map detail screens, documentation, or expanded information
  /// panels.
  final String detailedDescription;

  /// Optional logo or icon associated with the map.
  ///
  /// This can be used for branding, attribution, or visual identification in
  /// the UI.
  final Uri? logoUri;

  /// Logical layers available for this map.
  ///
  /// These are higher-level application layers, not one-to-one
  /// MapLibre style layers. A single [HikeKitMapLayer] may contain multiple
  /// MapLibre layers, sources, and sprite dependencies.
  final IList<HikeKitMapLayer> layers;

  /// Generates the final MapLibre style JSON for a selected set of layers.
  ///
  /// The generator receives the currently visible logical layers and should
  /// return a complete MapLibre style JSON string that can be loaded directly by
  /// the MapLibre runtime.
  ///
  /// The returned JSON is the top-level style document. In other words, the
  /// layer fragments from [HikeKitMapLayer.mapLibreLayers] belong under the
  /// document's `layers` array, the source fragments from
  /// [HikeKitMapLayer.sourceDependencies] belong under the document's `sources`
  /// object, and sprite dependencies should be represented in the document's
  /// sprite configuration according to the MapLibre style format used by the
  /// app.
  final MapLibreStyleGenerator mapLibreStyleGenerator;
}

/// Represents a user-facing logical map layer.
///
/// A [HikeKitMapLayer] is an application-level layer that can be shown,
/// hidden, listed in the UI, or selected by the user. It may expand into
/// multiple MapLibre style layers and may depend on several sources or sprites.
///
/// The JSON held by this class is not a complete MapLibre style document. It is
/// a set of reusable style fragments that the owning [TileMap] style generator
/// combines with the fragments from other visible logical layers.
class HikeKitMapLayer {
  const HikeKitMapLayer({
    required this.name,
    required this.shortDescription,
    this.logoUri,
    required this.mapLibreLayers,
    required this.sourceDependencies,
    required this.spriteDependencies,
  });

  /// Human-readable name of the layer.
  ///
  /// This is intended for display in the UI, for example in a layer selector.
  final String name;

  /// Short user-facing description of the layer, for explaining what this
  /// layer shows.
  final String shortDescription;

  /// Optional logo or icon associated with this layer.
  ///
  /// This can be used in layer lists, legends, or extension/plugin UIs.
  final Uri? logoUri;

  /// MapLibre style layers required to render this logical layer.
  ///
  /// A logical layer may require multiple MapLibre layers. For example, a trail
  /// layer may contain one line layer for the trail path, another line layer for
  /// casing, and a symbol layer for labels or icons.
  ///
  /// Each [MapLibreLayer.layerJson] value is one object from a MapLibre style
  /// document's top-level `layers` array.
  final IList<MapLibreLayer> mapLibreLayers;

  /// MapLibre sources required by [mapLibreLayers].
  ///
  /// These source definitions should be included in the final MapLibre style
  /// whenever this logical layer is visible. Each source must be placed in the
  /// top-level `sources` object of the generated style and keyed by the source
  /// id used by the MapLibre layer `source` fields.
  final IList<MapLibreSource> sourceDependencies;

  /// Sprite definitions dependencies required by this layer.
  ///
  /// These are used for icons and image patterns referenced by MapLibre layers.
  /// The final style generator is responsible for translating these fragments
  /// into the style document's sprite configuration.
  final IList<MapLibreSprites> spriteDependencies;
}

/// Wraps a raw MapLibre style layer JSON object.
///
/// This object represents a single MapLibre rendering layer, such as a `fill`,
/// `line`, `symbol`, `circle`, `raster`, or `background` layer.
///
/// It corresponds to one entry inside the top-level `layers` array of a
/// MapLibre style document.
class MapLibreLayer {
  const MapLibreLayer({required this.layerJson});

  /// Raw MapLibre layer JSON object.
  ///
  /// This must be a single layer object, for example:
  ///
  /// ```json
  /// {
  ///   "id": "trail-line",
  ///   "type": "line",
  ///   "source": "trails",
  ///   "source-layer": "trail",
  ///   "paint": { "line-color": "#26734d" }
  /// }
  /// ```
  ///
  /// The exact fields depend on the layer type. Common fields include `id`,
  /// `type`, `source`, `source-layer`, `layout`, `paint`, `filter`, `minzoom`,
  /// and `maxzoom`.
  final Map<String, Object?> layerJson;
}

/// Wraps a raw MapLibre source JSON object.
///
/// A source defines where MapLibre loads data from. This may be a vector tile
/// source, raster tile source, GeoJSON source, image source, video source,
/// DEM source, or another source type supported by MapLibre.
///
/// It corresponds to one value inside the top-level `sources` object of a
/// MapLibre style document. The key for that object is the source id referenced
/// by MapLibre layer `source` fields.
class MapLibreSource {
  const MapLibreSource({required this.sourceJson});

  /// Raw MapLibre source JSON object.
  ///
  /// This must be a single source definition, for example:
  ///
  /// ```json
  /// {
  ///   "type": "vector",
  ///   "tiles": ["https://example.com/tiles/{z}/{x}/{y}.pbf"],
  ///   "minzoom": 0,
  ///   "maxzoom": 14
  /// }
  /// ```
  ///
  /// The source id is not stored inside this map unless the app's style
  /// generator chooses to do so. The generator must know which key to use when
  /// inserting this object into the final style's `sources` object.
  final Map<String, Object?> sourceJson;
}

/// Wraps raw MapLibre sprite dependency JSON.
///
/// Sprites are used by MapLibre for icons and image patterns. A sprite
/// dependency may describe sprite source configuration needed by one or more
/// MapLibre symbol or pattern layers.
///
/// Sprite dependencies are fragments of the final style's sprite configuration,
/// not standalone style documents.
class MapLibreSprites {
  const MapLibreSprites({required this.spriteJson});

  /// Raw sprite dependency JSON object.
  ///
  /// The expected shape depends on the sprite format supported by the style
  /// generator. For apps that use named sprite sources, this map typically
  /// contains fields such as `id` and `url`, for example:
  ///
  /// ```json
  /// {
  ///   "id": "trail-icons",
  ///   "url": "https://example.com/sprites/trails"
  /// }
  /// ```
  ///
  /// The style generator must translate these dependency objects into the
  /// top-level `sprite` configuration of the final MapLibre style document and
  /// ensure icon names referenced from layer `layout.icon-image` expressions are
  /// available there.
  final Map<String, Object?> spriteJson;
}