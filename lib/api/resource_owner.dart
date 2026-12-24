/// What environment variables, storages and scheduled tasks belong to. The API
/// has the same routes for each kind, under its own path.
enum OwnerKind {
  application('applications'),
  database('databases'),
  service('services');

  const OwnerKind(this.path);

  final String path;
}

typedef ResourceOwner = ({OwnerKind kind, String uuid});
