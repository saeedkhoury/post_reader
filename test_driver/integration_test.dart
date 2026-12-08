import 'dart:io';
import 'dart:convert';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  await integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      final file = File('submission/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes);
      return bytes.isNotEmpty;
    },
    responseDataCallback: (data) async {
      if (data == null) return;
      final report = Map<String, dynamic>.from(data)..remove('screenshots');
      await File('docs/live_verification.json')
          .writeAsString(const JsonEncoder.withIndent('  ').convert(report));
    },
  );
}
