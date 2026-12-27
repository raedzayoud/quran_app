import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

bool _registered = false;

void registerAppLicenses() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['quran_mushaf'],
      await rootBundle.loadString(
        'packages/quran_mushaf/assets/LICENSE.madina_font.txt',
      ),
    );
    yield LicenseEntryWithLineBreaks(const [
      'Quran Mushaf',
    ], await rootBundle.loadString('assets/legal/NOTICE.txt'));
  });
}
