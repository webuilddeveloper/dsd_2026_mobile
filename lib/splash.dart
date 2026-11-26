import 'dart:async';
import 'package:dsd/blank_page/dialog_fail.dart';
import 'package:dsd/menu.dart';
import 'package:dsd/shared/api_provider.dart';
// import 'package:dsd/style_theme.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final Future<List<Map<String, dynamic>>> _splashData;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _splashData = _loadDemoData();
    requestLocationPermission();
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  Future<void> requestLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      debugPrint('Location services are disabled.');
      return;
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('Location permissions are permanently denied.');
      return;
    }
  }

  Future<List<Map<String, dynamic>>> _loadDemoData() async {
    await Future.delayed(Duration(seconds: 1)); // จำลองโหลดข้อมูล
    final data = await postDio("${splash}read", {});
    return (data as List).cast<Map<String, dynamic>>();
    // return [
    //   {"timeOut": "2000"}, // ตัวอย่างข้อมูลจำลอง
    // ];
  }

  void _openMenu() {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const Menu(showStartupPopup: true),
      ),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        return Future.value(false);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: _splashData,
          builder: (context, snapshot) {
            final data = snapshot.data;
            if (data != null) {
              final milliseconds =
                  data.isEmpty
                      ? 0
                      : int.tryParse(data.first['timeOut'].toString()) ?? 0;
              _navigationTimer ??= Timer(
                Duration(seconds: (milliseconds / 1000).round()),
                _openMenu,
              );
              return data.isNotEmpty
                  ? SizedBox.expand(
                    child: Image.network(
                      data.first['imageUrl'],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  )
                  : Container();
            } else if (snapshot.hasError) {
              return Center(
                child: Container(
                  color: Colors.white,
                  child: dialogFail(context, reloadApp: true),
                ),
              );
            } else {
              return Center(child: Container());
            }
          },
        ),
      ),
    );
  }
}
