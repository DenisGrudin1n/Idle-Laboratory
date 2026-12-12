/// Quits the process / returns to the OS home screen.
abstract class AppExitPort {
  Future<void> exitApp();
}
