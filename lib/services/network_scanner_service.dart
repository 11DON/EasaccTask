import 'package:network_info_plus/network_info_plus.dart';
import 'package:network_tools/network_tools.dart';

class NetworkScannerService {
  final networkInfo = NetworkInfo();

  // Method to get the subnet IP of the current device
  Future<String> _getSubnetIP() async {
    final ip = await networkInfo.getWifiIP();
    if (ip == null) {
      throw Exception("Unable to get device IP");
    }
    return ip.substring(0, ip.lastIndexOf('.'));
  }

  // Method to scan the network and return a list of active hosts
  Future<List<ActiveHost>> scanAllDevices() async {
    String subnet = await _getSubnetIP();
    final stream = HostScannerService.instance.getAllPingableDevices(
      subnet,
      firstHostId: 1,
      lastHostId: 254,
      progressCallback: (progress) {
        print("Scan progress: $progress%");
      },
    );

    // Empty list for storing found items
    List<ActiveHost> found = [];

    await for (final host in stream) {
      found.add(host);
    }

    return found;
  }

  // TO check if device is printer
  bool isPrinter(ActiveHost host) {
    const printerPorts = [9100, 515, 631];
    return host.openPorts.any((p) => printerPorts.contains(p.port));
  }
}
