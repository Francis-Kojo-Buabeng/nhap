/// Thrown when neither the server nor the data saved on the device can answer.
///
/// This is different from an empty result. For example, a missing roster means
/// "not published yet", but an unreachable one means "we do not know".
class DataUnavailableException implements Exception {
  const DataUnavailableException();

  @override
  String toString() => 'DataUnavailableException: no server or saved data';
}
