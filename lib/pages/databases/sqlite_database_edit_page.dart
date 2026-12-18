import 'database_form_page.dart';

class SqliteDatabaseEditPage extends DatabaseFormPage {
  const SqliteDatabaseEditPage({
    super.key,
    required super.context,
    required String databaseUuid,
  }) : super(
         serviceType: DatabaseServiceType.sqlite,
         databaseUuid: databaseUuid,
       );
}
