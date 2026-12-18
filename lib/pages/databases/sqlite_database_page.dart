import 'database_form_page.dart';

class SqliteDatabasePage extends DatabaseFormPage {
  const SqliteDatabasePage({
    super.key,
    required super.context,
    super.databaseUuid,
  }) : super(serviceType: DatabaseServiceType.sqlite);
}
