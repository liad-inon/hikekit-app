import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:hikekit/src/domain/entities/map_coordinate.dart';
import 'package:hikekit/src/domain/entities/map_feature/category.dart';
import 'package:hikekit/src/domain/entities/map_feature/data_entry/data_entry.dart';

/// Base definition for a feature that can be described on the map.
///
/// A [MapFeature] represents a user-facing geographic object with descriptive
/// information. The common fields hold the feature's display name, source data
/// entries, optional images, optional short description, and categories.
sealed class MapFeature {
  const MapFeature({
    required this.name,
    required this.dataEntries,
    required this.featureCategories,
    this.alternativeNames = const IList.empty(),
    this.imageURIs = const IList.empty(),
    required this.shortDescription,
  });

  /// Primary user-facing name of the feature.
  final String name;

  /// Source-specific information entries describing this feature.
  ///
  /// A feature can be described by multiple sources, such as OpenStreetMap,
  /// Wikipedia, HikeKit Wiki, or external extensions. Each entry keeps the
  /// source identity, source-specific id, summary data, and optional detailed
  /// info section.
  final IList<MapFeatureDataEntry> dataEntries;

  /// Alternative names for the same feature.
  ///
  /// These may come from source data, local names, or historical
  /// names. Mostly useful for future searching functionality.
  final IList<String> alternativeNames;

  /// Images representing the feature.
  ///
  /// URIs may point to local, remote, or extension-provided image locations.
  final IList<Uri> imageURIs;

  /// Short user-facing description of the feature.
  ///
  /// Suitable for compact UI surfaces such as search results, lists, and map
  /// previews.
  final String? shortDescription;

  /// Categories that classify this feature for filtering, search, or display.
  final IList<MapFeatureCategory> featureCategories;
}

/// A map feature represented by a single geographic point.
///
/// Waypoints are used for point-like objects that contain information, such as
/// peaks, springs, viewpoints, shelters, or other places that can be
/// represented by one coordinate.
class Waypoint extends MapFeature {
  const Waypoint({
    required super.name,
    required super.dataEntries,
    required super.featureCategories,
    super.alternativeNames,
    super.imageURIs,
    required super.shortDescription,
    required this.coordinate,
  });

  /// Coordinate of the point represented by this waypoint.
  final MapCoordinate coordinate;
}

/// A map feature represented by a polygonal area.
///
/// Areas are used for objects that cover a region and contain information, such
/// as parks, forests, lakes, reserves, or other bounded places.
class Area extends MapFeature {
  const Area({
    required super.name,
    required super.dataEntries,
    required super.featureCategories,
    super.alternativeNames,
    super.imageURIs,
    required super.shortDescription,
    required this.polygonVertices,
  });

  /// Vertices defining the area's polygon boundary.
  ///
  /// The vertices are ordered according to the polygon path used by the map
  /// data.
  final IList<MapCoordinate> polygonVertices;
}

/// A map feature representing a continuous path.
///
/// Used for information that applies along a path segment, such as trail
/// conditions, road history, hazards, or other details that belong to a stretch
/// of path rather than a single point.
class PathSection extends MapFeature {
  const PathSection({
    required super.name,
    required super.dataEntries,
    required super.featureCategories,
    super.alternativeNames,
    super.imageURIs,
    required super.shortDescription,
    required this.path,
  });

  /// Ordered coordinates forming this section's continuous path.
  final IList<MapCoordinate> path;
}

/// A map feature representing a route made from route sections.
///
/// A route separates the sections that build the main route from known
/// alternatives. The distinction is part of the route data model; source-specific
/// rules for deciding which section belongs in each list should live outside
/// this entity.
///
/// Each section is a [RouteSection], so route parts can carry their own
/// geometry, categories, source data entries, name, images, and description.
class Route extends MapFeature {
  const Route({
    required super.name,
    required super.dataEntries,
    required super.featureCategories,
    super.alternativeNames,
    super.imageURIs,
    required super.shortDescription,
    required this.officialSections,
    required this.alternativeSections,
    required this.relatedMapFeatures,
    required this.journals,
  });

  /// Sections that build the main route path.
  final IList<RouteSection> officialSections;

  /// Known alternative sections related to this route.
  ///
  /// These sections can describe alternative paths, branches, detours, or other
  /// route-related sections that should be presented separately from the main
  /// route path.
  final IList<RouteSection> alternativeSections;

  /// Map features that are relevant and related to this route. Like: Waypoints on
  /// the route, trail exit points, sleeping places near the route, etc.
  final IList<MapFeature> relatedMapFeatures;

  /// Recorded journeys, itineraries, or accounts associated with this route.
  final IList<RouteJournal> journals;
}

/// A [PathSection] that represents a path section of a [Route].
class RouteSection extends PathSection {
  const RouteSection({
    required super.name,
    required super.dataEntries,
    required super.featureCategories,
    super.alternativeNames,
    super.imageURIs,
    required super.shortDescription,
    required super.path,
    required this.parentRoute,
  });

  /// The route the section belongs to.
  final Route parentRoute;
}

/// A recorded or described journey along a parent route.
///
/// A [RouteJournal] represents a route-specific travel account, itinerary, or
/// journal entry. It reuses the [Route] shape so a journal can describe the
/// actual sections followed, any alternatives taken, and its own source data,
/// description, categories, names, and images.
///
/// Journals belong to a parent [Route] but do not contain nested journals of
/// their own. Waypoints that are relevant to the journal are stored separately
/// in [RouteJournal.routePoints].
class RouteJournal extends Route {
  const RouteJournal({
    required super.name,
    required super.dataEntries,
    required super.featureCategories,
    super.alternativeNames,
    super.imageURIs,
    required super.shortDescription,
    required super.officialSections,
    required super.alternativeSections,
    required this.parentRoute,
    required this.routePoints,
  }) : super(
         journals: const IList.empty(),
         relatedMapFeatures: const IList.empty(),
       );

  /// Route this journal describes.
  final Route parentRoute;

  /// Waypoints that are specifically relevant to this journal.
  ///
  /// These can represent journal stops, overnight points, resupply points,
  /// notable locations, or other route points mentioned by the journal.
  final IList<Waypoint> routePoints;
}
