import 'package:get_it/get_it.dart';

/// The one service locator. Registration happens in lib/app/di; features
/// only read from it, so core never depends on any feature.
final GetIt sl = GetIt.instance;
