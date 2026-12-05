import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ui/app.dart';

Future<void> main() async {
  runZonedGuarded<void>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Production crash guards: never crash out or show a red screen of death.
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
      };
      PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
        return true;
      };
      ErrorWidget.builder = (FlutterErrorDetails details) {
        return const Material(
          color: Color(0xFF150B42),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'PRISM FORGE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        );
      };

      try {
        await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
          DeviceOrientation.portraitUp,
        ]);
      } catch (_) {
        // Safe fallback on tablets / split-screen environments.
      }
      runApp(PrismForgeApp());
    },
    (Object error, StackTrace stack) {
      // Top-level zone shield prevents unexpected async errors from terminating the app.
    },
  );
}
