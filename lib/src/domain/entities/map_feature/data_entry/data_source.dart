/// Identifies the origin of a map feature data entry.
///
/// A data source describes where a map feature data entry came from. It is used
/// for attribution, source-specific identity, and choosing how source-provided
/// content should be interpreted by the rest of the app.
///
/// The source object is intentionally small: it names the provider, while the
/// entry itself stores the source-specific feature id and descriptive data.
sealed class DataEntrySource {
  const DataEntrySource(this.name);

  /// Human-readable source name.
  ///
  /// This value can be shown in UI surfaces that need attribution or source
  /// selection.
  final String name;
}

/// Data source for information originating from OpenStreetMap.
final class OsmDataSource extends DataEntrySource {
  const OsmDataSource() : super("OpenStreetMap");
}

/// Data source for information originating from Wikipedia.
final class WikipediaDataSource extends DataEntrySource {
  const WikipediaDataSource() : super("Wikipedia");
}

/// Data source for information originating from the HikeKit Wiki.
final class HikeKitWikiDataSource extends DataEntrySource {
  const HikeKitWikiDataSource() : super("HikeKit Wiki");
}

/// Data source for information provided by an external extension.
///
/// Extensions are loaded dynamically at runtime with their provided [name].
class ExternalExtensionDataSource extends DataEntrySource {
  const ExternalExtensionDataSource(super.name);
}