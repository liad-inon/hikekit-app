# HikeKit

HikeKit is a Flutter app for hiking map experiences.

## Tile Maps

`TileMap` is a domain entity that describes a selectable tile-based map. It
contains user-facing metadata and the logical `AppMapLayer` entries exposed
by that map.

MapLibre style generation is intentionally kept outside `TileMap`. Rendering
services compose style documents from selected layers, using each layer's
MapLibre layer, source, and sprite fragments as input.
