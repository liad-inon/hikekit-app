import 'package:uuid/uuid.dart' as uuid_generation;

const _uidGenerator = uuid_generation.Uuid();

/// Uuid wrapper object were each instance generate its own UUID using UUID v4.
///
/// Support `.toString`, `.hashCode`, `.operator==`.
/// Original value can be accessed by `.value` filed.
class Uuid {
  Uuid() : value = _uidGenerator.v4();

  final String value;

  @override
  String toString() => value;

  @override
  operator ==(other) => other is Uuid && other.value == value;

  @override
  int get hashCode => value.hashCode;
}
