import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:post_reader/api_service.dart';
import 'package:post_reader/main.dart';

String postsJson() => jsonEncode(
  List.generate(
    100,
    (i) => {
      'userId': 1,
      'id': i + 1,
      'title': 'Post ${i + 1}',
      'body': 'Body ${i + 1}',
    },
  ),
);

Future<void> mount(WidgetTester tester, MockClient client) async {
  final api = ApiService(client: client);
  addTearDown(api.close);
  await tester.pumpWidget(MaterialApp(home: PostListScreen(api: api)));
}

void main() {
  testWidgets('spinner, 100-item list, cached future and pull-to-refresh', (
    tester,
  ) async {
    var gets = 0;
    final pending = Completer<http.Response>();
    await mount(
      tester,
      MockClient((_) {
        gets++;
        return gets == 1
            ? pending.future
            : Future.value(http.Response(postsJson(), 200));
      }),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(http.Response(postsJson(), 200));
    await tester.pumpAndSettle();
    expect(find.text('Post 1'), findsOneWidget);
    final list = tester.widget<ListView>(find.byType(ListView));
    expect(list.childrenDelegate.estimatedChildCount, 199);
    tester.element(find.byType(PostListScreen)).markNeedsBuild();
    await tester.pump();
    expect(gets, 1);
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(gets, 2);
  });

  testWidgets(
    'offline error, Retry recovery and failed refresh have no uncaught errors',
    (tester) async {
      var gets = 0;
      await mount(
        tester,
        MockClient((_) async {
          gets++;
          if (gets != 2) throw http.ClientException('Network unavailable');
          return http.Response(postsJson(), 200);
        }),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Network unavailable'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Post 1'), findsOneWidget);
      await tester.tap(find.byTooltip('Refresh posts'));
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('empty state remains refreshable', (tester) async {
    var gets = 0;
    await mount(
      tester,
      MockClient((_) async {
        gets++;
        return http.Response('[]', 200);
      }),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('No posts available'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(gets, 2);
  });

  testWidgets(
    'send shows returned ID, prevents duplicates, leaves list unchanged',
    (tester) async {
      var sends = 0;
      final pending = Completer<http.Response>();
      await mount(
        tester,
        MockClient((request) async {
          if (request.method == 'GET') return http.Response(postsJson(), 200);
          sends++;
          return pending.future;
        }),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Send post'));
      await tester.pump();
      expect(
        tester
            .widget<FloatingActionButton>(find.byType(FloatingActionButton))
            .onPressed,
        isNull,
      );
      pending.complete(
        http.Response(
          jsonEncode({
            'userId': 1,
            'id': 101,
            'title': 'Hello from Flutter',
            'body': 'My first POST',
          }),
          201,
        ),
      );
      await tester.pumpAndSettle();
      expect(sends, 1);
      expect(find.text('Created post #101'), findsOneWidget);
      expect(find.text('Hello from Flutter'), findsNothing);
      expect(find.text('Post 1'), findsOneWidget);
    },
  );

  testWidgets('POST failure shows error and re-enables send', (tester) async {
    await mount(
      tester,
      MockClient(
        (request) async => request.method == 'GET'
            ? http.Response(postsJson(), 200)
            : http.Response('{}', 500),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Send post'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Failed to create post (500)'), findsOneWidget);
    expect(
      tester
          .widget<FloatingActionButton>(find.byType(FloatingActionButton))
          .onPressed,
      isNotNull,
    );
  });
}
