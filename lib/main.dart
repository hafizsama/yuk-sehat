import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app.dart';
import 'core/widgets/app_restart_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Nonaktifkan pengunduhan font melalui internet.
  GoogleFonts.config.allowRuntimeFetching = false;

  // Daftarkan lisensi font Plus Jakarta Sans.
  LicenseRegistry.addLicense(() async* {
    final String license = await rootBundle.loadString('assets/fonts/OFL.txt');

    yield LicenseEntryWithLineBreaks(['Plus Jakarta Sans'], license);
  });

  runApp(const AppRestartScope(child: YukSehatApp()));
}
