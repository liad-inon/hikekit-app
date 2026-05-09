/// Detailed source-provided content for a map feature data entry.
///
/// A [DataEntryInfoSection] pairs raw content with the format required to render
/// that content. The raw content is intentionally not normalized here: it may be
/// plain text, markdown, wikitext, or another source-defined structure supported
/// by an [InfoSectionRenderFormat].
///
/// The type parameter keeps the raw content and render format aligned. For
/// example, [TextRenderFormat], [GitHubMarkdownRenderFormat], and
/// [WikitextRenderFormat] all render `String` content.
final class DataEntryInfoSection<rawContentType> {
  const DataEntryInfoSection({
    required this.rawContent,
    required this.contentRenderFormat,
  });

  /// Raw detailed content exactly as provided or produced by the data source.
  ///
  /// Consumers should interpret this value according to [contentRenderFormat]
  /// rather than assuming it is plain user-visible text.
  final rawContentType rawContent;

  /// Rendering format that specifies how [rawContent] should be displayed.
  final InfoSectionRenderFormat<rawContentType> contentRenderFormat;
}

/// Describes how [DataEntryInfoSection.rawContent] should be rendered.
///
/// The generic [ContentType] is the Dart type of [DataEntryInfoSection.rawContent] supported by
/// this format. Renderers can use concrete subclasses to choose the appropriate
/// parser and presentation.
sealed class InfoSectionRenderFormat<ContentType> {
  const InfoSectionRenderFormat();
}

/// Specify rendering [DataEntryInfoSection.rawContent] of type [String] as plain text.
final class TextRenderFormat extends InfoSectionRenderFormat<String> {
  const TextRenderFormat();
}

/// Specify rendering [DataEntryInfoSection.rawContent] of type [String] as GitHub-flavored Markdown.
final class GitHubMarkdownRenderFormat extends InfoSectionRenderFormat<String> {
  const GitHubMarkdownRenderFormat();
}

/// Specify rendering [DataEntryInfoSection.rawContent] of type [String] as wikitext.
final class WikitextRenderFormat extends InfoSectionRenderFormat<String> {
  const WikitextRenderFormat();
}