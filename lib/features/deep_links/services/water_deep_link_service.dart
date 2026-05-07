import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter_bloc_project_starter/common/services/app_bootstrapper.dart';

class WaterDeepLinkService {
  WaterDeepLinkService({
    AppLinks? appLinks,
  }) : _appLinks = appLinks ?? AppLinks();

  final AppLinks _appLinks;

  Stream<Uri> get uriStream => _appLinks.uriLinkStream;

  Future<Uri?> getInitialUri() => _appLinks.getInitialLink();

  String get shareDomain {
    // Вставляем твои реальные домены из Firebase Hosting
    if (flutterFlavor.isProd) {
      // Когда создашь ПРОД проект, замени это на реальный домен прода
      return 'daily-water-tracker.web.app';
    }
    // Твой текущий рабочий DEV домен
    return 'daily-water-tracker-dev.web.app';
  }

  Uri buildShareProgressUri({required int ml}) {
    return Uri.https(
      shareDomain,
      '/share',
      <String, String>{'ml': '$ml'},
    );
  }
}