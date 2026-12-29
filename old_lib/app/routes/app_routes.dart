part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const HOME = _Paths.HOME;
  static const CHANNEL = _Paths.CHANNEL;
  static const FAVORITES = _Paths.FAVORITES;
  static const PLAYER = _Paths.PLAYER;
}

abstract class _Paths {
  static const HOME = '/home';
  static const CHANNEL = '/channel';
  static const FAVORITES = '/favorites';
  static const PLAYER = '/player';
}
