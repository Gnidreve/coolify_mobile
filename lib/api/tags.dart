import 'api_support.dart';
import 'resource_owner.dart';

/// A tag of the team, which groups resources.
class ResourceTag {
  const ResourceTag(this.raw);

  final JsonMap raw;

  String get uuid => '${raw['uuid'] ?? ''}';
  String get name => '${raw['name'] ?? ''}';
}

/// An application or service that has a certain tag.
typedef TaggedResource = ({
  OwnerKind kind,
  String uuid,
  String name,
  String status,
});
