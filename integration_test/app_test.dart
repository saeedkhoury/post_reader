import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:post_reader/api_service.dart';
import 'package:post_reader/main.dart';

// Every successful response comes from the real assigned API. Holding the first
// response briefly lets the driver capture the otherwise transient spinner.
class ObservedClient extends http.BaseClient {
  final inner = http.Client();
  final releaseFirst = Completer<void>();
  final evidence = <Map<String, Object?>>[];
  int gets = 0;
  bool offline = false;
  bool invalidPath = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (offline) {
      throw http.ClientException('Network unavailable (offline test)');
    }
    final actual = invalidPath
        ? http.Request(
            request.method,
            Uri.parse('${ApiService.baseUrl}/postsXYZ'),
          )
        : request;
    final response = await inner.send(actual);
    evidence.add({
      'method': actual.method,
      'url': actual.url.toString(),
      'status': response.statusCode,
    });
    if (request.method == 'GET' && ++gets == 1) await releaseFirst.future;
    return response;
  }

  @override
  void close() {
    inner.close();
    super.close();
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('live API, required screenshots, refresh and failure recovery', (
    tester,
  ) async {
    final client = ObservedClient();
    final api = ApiService(client: client);
    addTearDown(api.close);
    final one = await http.get(Uri.parse('${ApiService.baseUrl}/posts/1'));
    expect(one.statusCode, 200);
    expect(jsonDecode(one.body)['id'], 1);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
        home: PostListScreen(api: api),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await binding.takeScreenshot('01_loading');
    client.releaseFirst.complete();
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(
      find.text(
        'sunt aut facere repellat provident occaecati excepturi optio reprehenderit',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ListView>(find.byType(ListView))
          .childrenDelegate
          .estimatedChildCount,
      199,
    );
    await binding.takeScreenshot('02_post_list');
    await tester.tap(find.byTooltip('Send post'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Created post #101'), findsOneWidget);
    await binding.takeScreenshot('03_created_post');
    final before = client.gets;
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(client.gets, greaterThan(before));
    client.invalidPath = true;
    await tester.tap(find.byTooltip('Refresh posts'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.textContaining('Failed to load posts (404)'), findsOneWidget);
    client.invalidPath = false;
    client.offline = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Network unavailable'), findsOneWidget);
    client.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byType(ListView), findsOneWidget);
    expect(tester.takeException(), isNull);
    binding.reportData ??= {};
    binding.reportData!['live_requests'] = client.evidence;
    binding.reportData!['notes'] = 'Loading screenshot holds the first real response until capture. Offline failure is injected; GET, POST, invalid URL and recovery use real network.';
  });
}
