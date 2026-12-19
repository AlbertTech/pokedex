import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/core/di/service_locator.dart';

/// The only screens a notification or an outside link may open. Anything
/// else is ignored rather than trusted.
final _allowedLink = RegExp(r'^/pokedex/pokemon/\d{1,5}$');

bool isAllowedDeepLink(String link) => _allowedLink.hasMatch(link);

/// Opens [link] on top of the current screen, once the app has drawn its
/// first frame.
void openDeepLink(String link) {
  if (!isAllowedDeepLink(link)) return;
  WidgetsBinding.instance
    ..addPostFrameCallback((_) => sl<GoRouter>().push(link))
    // The app may be idle in the background; make sure a frame comes.
    ..scheduleFrame();
}
