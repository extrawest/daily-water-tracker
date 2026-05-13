import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc_project_starter/common/services/app_bootstrapper.dart';
import 'package:logging/logging.dart';

final log = Logger('EW');

class LoggerBootstrapper {
  Future<void> setupLogger() async {
    Logger.root.level = flutterFlavor.isProd ? Level.OFF : Level.ALL;
    Logger.root.onRecord.listen((record) {
      // It's used for printing in dev environment
      // ignore: avoid_print
      print(
        '${record.level.name}, ${record.time}, '
        'Msg: ${record.message}, '
        '${record.error != null ? 'Error: ${record.error}, ' : ''}'
        '${record.stackTrace != null ? 'StackTrace: ${record.stackTrace}' : ''}',
      );
    });

    if (flutterFlavor.isProd) {
      EasyLocalization.logger.enableBuildModes = [];
    }
  }
}
