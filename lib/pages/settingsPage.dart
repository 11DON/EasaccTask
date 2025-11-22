import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:isaacc_task/components/myButton.dart';
import 'package:isaacc_task/components/my_textField.dart';
import 'package:isaacc_task/pages/webView.dart';
import 'package:isaacc_task/provider/bluetooth_scanner_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:isaacc_task/provider/scanner_provider.dart';
import 'package:provider/provider.dart';

class Settingspage extends StatefulWidget {
  const Settingspage({super.key});

  @override
  State<Settingspage> createState() => _SettingspageState();
}

class _SettingspageState extends State<Settingspage> {
  @override
  Widget build(BuildContext context) {
    /////Provider of Network ,Url textController
    final _urlController = TextEditingController();
    final NetworkProvider = Provider.of<ScannerProvider>(context);
    final btProvider = Provider.of<BluetoothScannerProvider>(context);
    // MediaQuery for responsive sizing
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return SafeArea(
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(title: const Text('Settings Page')),
            body: SingleChildScrollView(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.language,
                                size: screenWidth * 0.1,
                                color: Colors.blue,
                              ),
                              Text(
                                "Website URL",
                                style: TextStyle(
                                  fontSize: screenWidth * 0.05,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.04),
                      //
                      //
                      // Website Url
                      //
                      //
                      MyTextfield(
                        hintText: "Enter Website URL",
                        width: screenWidth * 0.8,
                        controller: _urlController,
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      //
                      //
                      // Go to WebView
                      //
                      //
                      MyButton(
                        label: "Go to URL",

                        onPressed: () {
                          final url = _urlController.text.trim();
                          if (url.isNotEmpty) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => Webview(
                                  url: url.startsWith("http")
                                      ? url
                                      : "http://$url",
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Please enter a valid URL"),
                              ),
                            );
                          }
                        },
                      ),
                      SizedBox(height: screenHeight * 0.05),
                      //
                      //
                      // SCAN FOR DEVICES
                      //
                      //
                      Row(
                        children: [
                          Icon(
                            Icons.wifi,
                            size: screenWidth * 0.1,
                            color: Colors.blue,
                          ),

                          Text(
                            "Network Devices",
                            style: TextStyle(
                              fontSize: screenWidth * 0.05,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.04),
                        ],
                      ),
                      //
                      // Snackbar to indicate Device Scanning and Improve UI Experience
                      //
                      Column(
                        children: [
                          ElevatedButton(
                            onPressed: NetworkProvider.isScanning
                                ? null
                                : () async {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text("Scanning For Devices"),
                                        duration: Duration(seconds: 1),
                                      ),
                                    );
                                    await Future.delayed(
                                      const Duration(seconds: 1),
                                    );
                                    await NetworkProvider.scanForDevices();
                                  },
                            child: Text(
                              'Scan for Devices',
                              style: TextStyle(color: Colors.blue),
                            ),
                          ),
                          const SizedBox(height: 20),
                          //
                          //
                          // List to Show The Found Devices using IP adressses
                          //
                          //
                          NetworkProvider.devices.isEmpty
                              ? const Text("No devices found")
                              : DropdownButton<String>(
                                  value:
                                      NetworkProvider.selectedDevice?.address,
                                  hint: const Text("Select Device"),
                                  items: NetworkProvider.devices.map((device) {
                                    return DropdownMenuItem<String>(
                                      value: device.address,
                                      child: Text(
                                        "Device At ${device.address} (${device.hostName ?? 'Unknown'})",
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (ip) {
                                    final selected = NetworkProvider.devices
                                        .firstWhere((d) => d.address == ip);
                                    NetworkProvider.selectDevice(selected);
                                  },
                                ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.03),
                      //
                      //
                      // List to Show The Found Devices using BlueTooth
                      //
                      //
                      Row(
                        children: [
                          Icon(
                            Icons.bluetooth,
                            size: screenWidth * 0.1,
                            color: Colors.blue,
                          ),

                          Text(
                            "Bluetooth Devices",
                            style: TextStyle(
                              fontSize: screenWidth * 0.05,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.04),
                        ],
                      ),
                      //
                      //
                      // Button to scan bluetooth devices
                      //
                      //
                      Column(
                        children: [
                          ElevatedButton(
                            onPressed: btProvider.isScanning
                                ? null
                                : () async {
                                    // Check app permissions first
                                    final granted = await btProvider
                                        .requestPermission();
                                    if (!granted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Please grant Bluetooth and Location permissions in app settings.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }

                                    // Check Bluetooth adapter state
                                    final bool btOn =
                                        await FlutterBluePlus.isOn;
                                    if (!btOn) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Please turn ON Bluetooth in system settings.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }

                                    // Check if location services are enabled at system level
                                    final serviceStatus = await Permission
                                        .locationWhenInUse
                                        .serviceStatus;
                                    if (serviceStatus !=
                                        ServiceStatus.enabled) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Please enable Location services in system settings.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }

                                    // All good -> start scan
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Scanning For Bluetooth Devices',
                                        ),
                                        duration: Duration(seconds: 1),
                                      ),
                                    );
                                    await Future.delayed(Duration(seconds: 1));
                                    await btProvider.startScan();
                                  },
                            child: Text(
                              'Scan for Devices',
                              style: TextStyle(color: Colors.blue),
                            ),
                          ),

                          const SizedBox(height: 20),
                          //
                          //
                          // List to Show The Found Devices using IP adressses
                          //
                          //
                          btProvider.devices.isEmpty
                              ? const Text("No devices found")
                              : DropdownButton<BluetoothDevice>(
                                  value: btProvider.selectedDevice,
                                  hint: const Text("Select Bluetooth Device"),
                                  items: btProvider.devices.map((device) {
                                    return DropdownMenuItem<BluetoothDevice>(
                                      value: device,
                                      child: Text(
                                        device.name.isNotEmpty
                                            ? device.name
                                            : device.id.id,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (device) {
                                    if (device != null) {
                                      btProvider.selecteDevice(device);
                                    }
                                  },
                                ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
