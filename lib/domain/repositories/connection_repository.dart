/// Whether the phone has a connection.
abstract interface class ConnectionRepository {
  /// True or false now, then again at every change.
  ///
  /// False is certain. True only means Wi-Fi or mobile data is on, which can
  /// still have no internet behind it, so never skip a saved copy because of it.
  Stream<bool> watchIsConnected();
}
