import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:nhap/domain/repositories/connection_repository.dart';

class DeviceConnectionRepository implements ConnectionRepository {
  @override
  Stream<bool> watchIsConnected() async* {
    final connectivity = Connectivity();
    yield _isConnected(await connectivity.checkConnectivity());
    yield* connectivity.onConnectivityChanged.map(_isConnected);
  }

  static bool _isConnected(List<ConnectivityResult> results) =>
      !results.contains(ConnectivityResult.none);
}
