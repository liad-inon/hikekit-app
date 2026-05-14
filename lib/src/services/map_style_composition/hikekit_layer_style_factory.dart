/// Provides factory methods for creating [HikeKitLayerStyle]
library;

import 'dart:convert';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:hikekit/src/domain/entities/tile_map.dart';
import 'package:hikekit/src/domain/entities/uuid.dart';
import 'package:hikekit/src/services/map_style_composition/exceptions.dart';

const _sourcesField = "sources";
const _sourceField = "source";
const _layersField = "layers";
const _idField = "id";
const _spriteField = "sprite";

const _spriteReferenceFields = [
  "background-pattern",
  "fill-pattern",
  "line-pattern",
  "fill-extrusion-pattern",
  "icon-image",
];

extension HikeKitLayerStyleFactory on HikeKitLayerStyle {
  /// Builds a [HikeKitLayerStyle] from a JSON following the HikeKit layer style spec.
  ///
  /// The HikeKit layer style spec is a subset of MapLibre style spec.
  /// All HikeKit layer style specs are valid MapLibre specs, but not the other way around.
  ///
  /// This function validates given JSON style. And than replaces the sources, layers
  /// and sprites IDs with new UUIDs to prevent collisions with other layer styles.
  /// And in the end returns [HikeKitLayerStyle] object.
  ///
  /// Throws [InvalidStyleJsonError] when [hikeKitLayerJson] is an invalid HikeKit layer style spec.
  static HikeKitLayerStyle fromJson(Map<String, Object?> hikeKitLayerJson) {
    if (kDebugMode) {
      _validateStyleSchema(hikeKitLayerJson);
    }

    hikeKitLayerJson = _deepCopyJsonObject(hikeKitLayerJson);
    hikeKitLayerJson = _fixPossibleSourceCollisions(hikeKitLayerJson);
    hikeKitLayerJson = _fixPossibleLayerCollisions(hikeKitLayerJson);
    hikeKitLayerJson = _fixPossibleSpriteCollisions(hikeKitLayerJson);

    final layers =
        ((hikeKitLayerJson[_layersField] ?? const []) as List<Object?>)
            .lockUnsafe;
    final sources =
        ((hikeKitLayerJson[_sourcesField] ?? const <String, Object?>{})
                as Map<String, Object?>)
            .lockUnsafe;
    final sprites =
        ((hikeKitLayerJson[_spriteField] ?? const []) as List<Object?>)
            .lockUnsafe;

    return HikeKitLayerStyle(
      mapLibreLayers: layers,
      mapLibreSources: sources,
      mapLibreSprites: sprites,
    );
  }
}

void _validateStyleSchema(Map<String, Object?> hikeKitLayerJson) {
  _validateMapLibreStyleSchema(hikeKitLayerJson);

  if (hikeKitLayerJson[_spriteField] is! List) {
    throw InvalidStyleJsonError(
      "Invalid HikeKit layer style: filed `$_spriteField` is not a list.",
    );
  }

  final sprites = hikeKitLayerJson[_spriteField] as List;

  if (sprites.any((spriteDefinition) => spriteDefinition["id"] == "default")) {
    for (var spriteIndex = 0; spriteIndex < sprites.length; spriteIndex++) {
      final sprite = sprites[spriteIndex] as Map;
      final id = sprite[_idField];

      if (id == 'default') {
        throw InvalidStyleJsonError(
          "Invalid HikeKit layer style at `$_spriteField[$spriteIndex].$_idField`: "
          "sprite id `default` is reserved for the base map style."
          "Change it to any other value for a fix.",
        );
      }
    }
  }
}

void _validateMapLibreStyleSchema(Map<String, Object?> hikeKitLayerJson) {
  // TODO - write development only js bridge to maplibre-gl-style-spec using a web view
  // this will be the best way to validate added layer styles at runtime
}

Map<String, dynamic> _fixPossibleSourceCollisions(
  Map<String, dynamic> hikeKitLayerJson,
) {
  if (!hikeKitLayerJson.containsKey(_sourcesField) ||
      hikeKitLayerJson[_sourcesField] is! Map ||
      !hikeKitLayerJson.containsKey(_layersField) ||
      hikeKitLayerJson[_layersField] is! List) {
    return hikeKitLayerJson;
  }

  final sources = hikeKitLayerJson[_sourcesField] as Map<String, dynamic>;

  final originalSourceIdToNewId = {
    for (final original in sources.keys) original: Uuid().value,
  };

  hikeKitLayerJson[_sourcesField] = _replaceSourceIdDefinitionsWithNew(
    sources,
    originalSourceIdToNewId,
  );

  hikeKitLayerJson[_layersField] = _replaceSourceIdReferencesWithNew(
    hikeKitLayerJson[_layersField],
    originalSourceIdToNewId,
  );

  return hikeKitLayerJson;
}

Map<String, dynamic> _replaceSourceIdDefinitionsWithNew(
  Map<String, dynamic> sources,
  Map<String, String> originalSourceIdToNewId,
) {
  for (final original in originalSourceIdToNewId.keys.toList()) {
    final newId = originalSourceIdToNewId[original]!;
    sources[newId] = sources[original];
    sources.remove(original);
  }

  return sources;
}

List<dynamic> _replaceSourceIdReferencesWithNew(
  List<dynamic> layers,
  Map<String, String> originalSourceIdToNewId,
) {
  for (var i = 0; i < layers.length; i++) {
    final layer = layers[i] as Map;

    if (layer.containsKey(_sourceField)) {
      final layerSource = layer[_sourceField];

      if (originalSourceIdToNewId.keys.contains(layerSource)) {
        layer[_sourceField] = originalSourceIdToNewId[layerSource]!;
      }
    }
  }

  return layers;
}

Map<String, dynamic> _fixPossibleLayerCollisions(
  Map<String, dynamic> hikeKitLayerJson,
) {
  if (!hikeKitLayerJson.containsKey(_layersField) ||
      hikeKitLayerJson[_layersField] is! List) {
    return hikeKitLayerJson;
  }

  final layers = hikeKitLayerJson[_layersField] as List;

  for (var layerIndex = 0; layerIndex < layers.length; layerIndex++) {
    final layer = layers[layerIndex] as Map;

    if (layer.containsKey(_idField)) {
      layer[_idField] = Uuid().value;
    }
  }

  return hikeKitLayerJson;
}

Map<String, dynamic> _fixPossibleSpriteCollisions(
  Map<String, dynamic> hikeKitLayerJson,
) {
  if (!hikeKitLayerJson.containsKey(_spriteField) ||
      hikeKitLayerJson[_spriteField] is! List) {
    return hikeKitLayerJson;
  }

  final Map<String, String> originalSpriteIdToNewId =
      _createReplacementSpriteIds(hikeKitLayerJson[_spriteField] as List);

  hikeKitLayerJson = _replaceSpriteIdDefinitionsWithNew(
    hikeKitLayerJson,
    originalSpriteIdToNewId,
  );

  hikeKitLayerJson = _replaceSpriteReferencesWithNew(
    hikeKitLayerJson,
    originalSpriteIdToNewId,
  );

  return hikeKitLayerJson;
}

Map<String, String> _createReplacementSpriteIds(List sprites) {
  final oldToNewIds = <String, String>{};

  for (var spriteIndex = 0; spriteIndex < sprites.length; spriteIndex++) {
    final sprite = sprites[spriteIndex] as Map;
    final id = sprite['id'];

    oldToNewIds[id] = Uuid().value;
  }

  return oldToNewIds;
}

Map<String, Object?> _replaceSpriteIdDefinitionsWithNew(
  Map<String, dynamic> hikeKitLayerJson,
  Map<String, String> originalSpriteIdToNewId,
) {
  for (
    var spriteIndex = 0;
    spriteIndex < hikeKitLayerJson[_spriteField].length;
    spriteIndex++
  ) {
    final originalId = hikeKitLayerJson[_spriteField][spriteIndex][_idField];
    final newId = originalSpriteIdToNewId[originalId]!;

    hikeKitLayerJson[_spriteField][spriteIndex][_idField] = newId;
  }

  return hikeKitLayerJson;
}

Map<String, Object?> _replaceSpriteReferencesWithNew(
  Map<String, Object?> hikeKitLayerJson,
  Map<String, String> originalSpriteIdToNewId,
) {
  return _traverseMutateJson(
    hikeKitLayerJson,
    (field) =>
        _replaceJsonFieldSourceReferenceWithNew(field, originalSpriteIdToNewId),
  );
}

Object? _replaceJsonFieldSourceReferenceWithNew(
  JsonNode field,
  Map<String, String> originalSpriteIdToNewId,
) {
  final isFieldSourceReference =
      field.value is String &&
      _spriteReferenceFields.contains(field.key) &&
      field.keyPath[0] == _layersField;

  if (isFieldSourceReference) {
    for (final originalId in originalSpriteIdToNewId.keys) {
      if (field.value.startsWith('$originalId:')) {
        final newId = originalSpriteIdToNewId[originalId]!;

        return (field.value as String).replaceFirst('$originalId:', '$newId:');
      }
    }
  }

  return field.value;
}

Map<KeyType, ValueType> _traverseMutateJson<KeyType, ValueType>(
  Map<KeyType, ValueType> json,
  Object? Function(JsonNode node) mutationFunction,
) {
  void traverseMutateField(JsonNode currentNode) {
    currentNode.parent?.value[currentNode.key] = mutationFunction(currentNode);

    final Iterable childrenKeys;
    switch (currentNode.value) {
      case Map field:
        childrenKeys = field.keys;
      case List field:
        childrenKeys = field.asMap().keys;
      default:
        return;
    }

    for (var childKey in childrenKeys) {
      traverseMutateField(
        JsonNode(
          value: currentNode.value[childKey],
          key: childKey,
          parent: currentNode,
          keyPath: currentNode.keyPath + [childKey],
        ),
      );
    }
  }

  final jsonCopy = _deepCopyJsonObject(json);

  traverseMutateField(
    JsonNode(value: jsonCopy, key: null, parent: null, keyPath: []),
  );

  return jsonCopy;
}

Map<KeyType, ValueType> _deepCopyJsonObject<KeyType, ValueType>(
  Map<KeyType, ValueType> json,
) {
  return jsonDecode(jsonEncode(json)) as Map<KeyType, ValueType>;
}

class JsonNode {
  JsonNode({
    required this.value,
    required this.key,
    required this.parent,
    required this.keyPath,
  });

  final dynamic value;
  final dynamic key;
  final JsonNode? parent;
  final List<dynamic> keyPath;
}
