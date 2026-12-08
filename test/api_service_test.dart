import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:post_reader/api_service.dart';
import 'package:post_reader/post.dart';

const sample = {'userId': 1, 'id': 1, 'title': 'Title', 'body': 'Body'};

void main() {
  test('model reads exact fields and excludes id from outgoing JSON', () {
    final post = Post.fromJson(sample);
    expect(post.userId, 1);
    expect(post.id, 1);
    expect(post.title, 'Title');
    expect(post.body, 'Body');
    expect(post.toJson(), {'userId': 1, 'title': 'Title', 'body': 'Body'});
    expect(const Post(userId: 1, title: 'x', body: 'y').id, isNull);
    expect(
      () => Post.fromJson({...sample, 'userId': '1'}),
      throwsA(isA<TypeError>()),
    );
  });

  test('GET uses assigned endpoint and maps the array', () async {
    final api = ApiService(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), '${ApiService.baseUrl}/posts');
        return http.Response(jsonEncode([sample]), 200);
      }),
    );
    addTearDown(api.close);
    expect((await api.fetchPosts()).single.title, 'Title');
  });

  test('POST sends JSON with correct header and parses created ID', () async {
    final api = ApiService(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), '${ApiService.baseUrl}/posts');
        expect(
          request.headers['content-type'],
          'application/json; charset=UTF-8',
        );
        expect(jsonDecode(request.body), {
          'userId': 1,
          'title': 'Hello from Flutter',
          'body': 'My first POST',
        });
        return http.Response(
          jsonEncode({
            ...jsonDecode(request.body) as Map<String, dynamic>,
            'id': 101,
          }),
          201,
        );
      }),
    );
    addTearDown(api.close);
    expect(
      (await api.createPost(
        const Post(
          userId: 1,
          title: 'Hello from Flutter',
          body: 'My first POST',
        ),
      )).id,
      101,
    );
  });

  for (final code in [404, 500]) {
    test('rejects HTTP $code for GET and POST', () async {
      final api = ApiService(
        client: MockClient((_) async => http.Response('{}', code)),
      );
      addTearDown(api.close);
      await expectLater(
        api.fetchPosts(),
        throwsA(predicate((e) => e.toString().contains('($code)'))),
      );
      await expectLater(
        api.createPost(const Post(userId: 1, title: 'x', body: 'y')),
        throwsA(predicate((e) => e.toString().contains('($code)'))),
      );
    });
  }

  test('both operations time out; production default is ten seconds', () async {
    final api = ApiService(
      client: MockClient((_) => Completer<http.Response>().future),
      timeout: const Duration(milliseconds: 5),
    );
    addTearDown(api.close);
    final normal = ApiService();
    addTearDown(normal.close);
    expect(normal.timeout, const Duration(seconds: 10));
    await expectLater(api.fetchPosts(), throwsA(isA<TimeoutException>()));
    await expectLater(
      api.createPost(const Post(userId: 1, title: 'x', body: 'y')),
      throwsA(isA<TimeoutException>()),
    );
  });

  test('empty array is valid, invalid JSON is surfaced', () async {
    final empty = ApiService(
      client: MockClient((_) async => http.Response('[]', 200)),
    );
    final invalid = ApiService(
      client: MockClient((_) async => http.Response('not json', 200)),
    );
    addTearDown(empty.close);
    addTearDown(invalid.close);
    expect(await empty.fetchPosts(), isEmpty);
    await expectLater(invalid.fetchPosts(), throwsA(isA<FormatException>()));
  });
}
