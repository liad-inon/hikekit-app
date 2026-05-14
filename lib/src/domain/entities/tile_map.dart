import 'package:fast_immutable_collections/fast_immutable_collections.dart';

/// Represents a complete tile-based map configuration.
///
/// A [TileMap] is the user-facing map definition. It contains descriptive
/// metadata and the logical layers exposed by the app.
///
/// Style generation is handled by services outside this entity. The app can use
/// the layer fragments from [layers] when composing a MapLibre style for the
/// selected map and visible layers.
class TileMap {
  const TileMap({
    required this.name,
    required this.isFromExternalExtension,
    required this.sourceName,
    required this.shortDescription,
    required this.detailedDescription,
    this.logoUri,
    required this.layers,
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
}

/// Represents a user-facing logical map layer.
///
/// An [HikeKitMapLayer] is an application-level layer that can be shown,
/// hidden, listed in the UI, or selected by the user. It may expand into
/// multiple MapLibre style layers and may depend on several sources or sprites.
///
/// The JSON held by this class is not a complete MapLibre style document. It is
/// a set of reusable style fragments that style composition services can combine
/// with fragments from other visible logical layers.
class HikeKitMapLayer<mapLibreRenderingData> {
  const HikeKitMapLayer({
    required this.name,
    required this.shortDescription,
    this.logoUri,
    required this.style,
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

  /// The style spec of the layer for rendering.
  final HikeKitLayerStyle style;
}

/// Type for describing user-facing layer styles, for rendering.
class HikeKitLayerStyle {
  const HikeKitLayerStyle({
    required this.mapLibreLayers,
    required this.mapLibreSources,
    required this.mapLibreSprites,
  });

  /// List of MapLibre style layers.
  final IList<Object?> mapLibreLayers;

  /// Map of MapLibre sources.
  final IMap<String, Object?> mapLibreSources;

  /// List of MapLibre sprite definitions.
  final IList<Object?> mapLibreSprites;
}
