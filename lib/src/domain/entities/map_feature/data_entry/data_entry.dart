import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:hikekit/src/domain/entities/map_feature/data_entry/info_section.dart';
import 'package:hikekit/src/domain/entities/map_feature/category.dart';
import 'package:hikekit/src/domain/entities/map_feature/data_entry/data_source.dart';
import 'package:hikekit/src/domain/entities/tile_map.dart';

/// Descriptive information about a single map feature from one source.
///
/// A [MapFeatureDataEntry] is the application-facing representation of feature
/// information supplied by a [DataEntrySource]. For example, the same map feature may
/// have one data entry from OpenStreetMap and another from Wikipedia.
///
/// The entry keeps source-specific identity and descriptive data such as the
/// feature name, alternative names, images, category, and short description. It
/// may also expose a detailed info section through [mainInfoSectionGetter].
///
/// This class is a data contract. It does not fetch, parse, or render the
/// detailed content itself; consumers use [dataSource], [idInDataSource], and
/// [mainInfoSectionGetter] to decide how to identify and present the entry.
@immutable
class MapFeatureDataEntry {
  const MapFeatureDataEntry({
    required this.dataSource,
    required this.idInDataSource,
    this.mapLayer,
    this.name,
    this.alternativeNames = const IList.empty(),
    this.imageURIs = const IList.empty(),
    this.shortDescription,
    this.category,
    this.mainInfoSectionGetter,
  });

  /// Source that provided this feature entry.
  ///
  /// The source identifies where the data came from, such as OpenStreetMap,
  /// Wikipedia, HikeKit Wiki, or an external extension.
  final DataEntrySource dataSource;

  /// The main feature name according to the data source.
  ///
  /// This value is source-specific and may differ from the canonical name used
  /// by the containing map feature.
  final String? name;

  /// Source-specific identifier of the feature.
  ///
  /// The value only needs to be unique within [dataSource]. It can represent an
  /// OSM element id, a wiki page id/title, an extension object id, or any other
  /// identifier used by the source.
  final String idInDataSource;

  /// The map layer displaying the feature in the map.
  ///
  /// This links the informational entry back to the logical map layer that can
  /// render the feature, when such a layer is known.
  final HikeKitMapLayer? mapLayer;

  /// List of alternative feature names according to the data source.
  final IList<String> alternativeNames;

  /// Images of the feature provided by the data source.
  ///
  /// URIs may point to local, remote, extension-provided, or otherwise
  /// source-defined image locations.
  final IList<Uri> imageURIs;

  /// Short source-provided description of the feature.
  ///
  /// Suitable for compact UI surfaces such as search results, previews, and
  /// summary cards.
  final String? shortDescription;

  /// Source-provided category of the feature.
  final MapFeatureCategory? category;

  /// Lazily returns the main detailed info section for this feature entry.
  ///
  /// The returned [DataEntryInfoSection] contains raw source content together
  /// with the render format that tells the UI how to present that content.
  ///
  /// This is a getter callback so implementations can defer loading or building
  /// detailed content until it is actually needed.
  final DataEntryInfoSection Function()? mainInfoSectionGetter;
}
