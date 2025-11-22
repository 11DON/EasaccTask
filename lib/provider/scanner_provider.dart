import 'dart:io';
import 'package:flutter/material.dart';
import 'package:isaacc_task/services/network_scanner_service.dart';

class ScannedDevice {
  final String address;
  final String? hostName;

  ScannedDevice({required this.address, required this.hostName});
}

class ScannerProvider extends ChangeNotifier {
  final NetworkScannerService scanner = NetworkScannerService();

  bool isScanning = false;
  List<ScannedDevice> devices = [];
  ScannedDevice? selectedDevice;

  // Reverse DNS lookup to get hostname
  Future<String?> resolveHostName(String ip) async {
    try {
      final host = await InternetAddress(ip).reverse();
      return host.host;
    } catch (_) {
      return null;
    }
  }

  Future<void> scanForDevices() async {
    isScanning = true;
    devices = [];
    selectedDevice = null;
    notifyListeners();

    try {
      final hosts = await scanner.scanAllDevices();

      for (var host in hosts) {
        // resolve hostname may take time, so await each separately
        String? resolved;
        try {
          resolved = (await InternetAddress(host.address).reverse()).host;
        } catch (_) {
          resolved = null;
        }

        // add device and update UI immediately
        devices.add(ScannedDevice(address: host.address, hostName: resolved));
        notifyListeners();
      }
    } catch (e) {
      print("Scanner error: $e");
    }

    isScanning = false;
    notifyListeners();
  }

  void selectDevice(ScannedDevice? device) {
    selectedDevice = device;
    notifyListeners();
  }
}
