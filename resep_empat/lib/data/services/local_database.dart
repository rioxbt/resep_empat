/// Barrel penyimpanan lokal lintas-platform:
/// - Android/desktop : file JSON di folder aplikasi (local_database_io.dart)
/// - Web             : SharedPreferences (localStorage) (local_database_web.dart)
library;

export 'local_database_io.dart' if (dart.library.html) 'local_database_web.dart';
