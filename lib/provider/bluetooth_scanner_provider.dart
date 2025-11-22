import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class BluetoothScannerProvider extends ChangeNotifier {
  List<BluetoothDevice> devices = [];
  BluetoothDevice? selectedDevice;
  bool isScanning = false;
  StreamSubscription<List<ScanResult>>? _scanSubscription;

  // Request necessary permissions and start scanning for Bluetooth devices
  Future<bool> requestPermission() async {
    final scanStats = await Permission.bluetoothScan.request();
    final connectStatus = await Permission.bluetoothConnect.request();
    final locationStatus = await Permission.locationWhenInUse.request();

    final allGranted =
        scanStats.isGranted &&
        connectStatus.isGranted &&
        locationStatus.isGranted;

    if (!allGranted) {
      print("Permission denied.Enable Bluetooth & Location to scan.");
    }
    return allGranted;
  }

  // check if Bluetooth is available and enabled

  Future<bool> isBLuetoothOn() async {
    return await BluetoothAdapterState.on == BluetoothAdapterState.on;
  }

  // start scanning for Bluetooth devices
  Future<void> startScan() async {
    if (isScanning) return;

    if (!await requestPermission()) return;
    if (!await isBLuetoothOn()) {
      print("bluetoothis is Off.cannot scan");
      return;
    }
    devices.clear();
    isScanning = true;
    notifyListeners();

    await FlutterBluePlus.stopScan();
    await _scanSubscription?.cancel();

    // Listen for scan results
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      for (var r in results) {
        if (!devices.contains(r.device)) {
          devices.add(r.device);
          notifyListeners();
        }
      }
      notifyListeners();
    });

    try {
      await FlutterBluePlus.startScan(
        timeout: Duration(seconds: 5),
        androidUsesFineLocation: true,
        androidScanMode: AndroidScanMode.lowLatency,
      );
      print("scan Finished");
    } catch (e) {
      print("Error during scan: $e");
    } finally {
      isScanning = false;
      notifyListeners();
    }
  }

  //  stop scanning
  Future<void> stopScan() async {
    if (!isScanning) return;

    await FlutterBluePlus.stopScan();
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    isScanning = false;
    notifyListeners();
  }

  // select a device from the list

  void selecteDevice(BluetoothDevice device) {
    selectedDevice = device;
    notifyListeners();
  }
}
