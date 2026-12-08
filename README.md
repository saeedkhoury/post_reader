# Post Reader — Lab2_APIs

Kinneret College Flutter API lab. The app loads 100 posts from JSONPlaceholder, supports pull-to-refresh and Retry, and sends the lab's sample post. A successful POST displays `Created post #101`; JSONPlaceholder does not persist the new post.

## Run

```sh
flutter pub get
flutter run -d chrome
```

Alternatively, select an iOS simulator or Android emulator from `flutter devices` with `flutter run -d DEVICE_ID`. No API key or account is required. The optional Ask AI challenge is not included.

## How the app works

`lib/api_service.dart` sends GET `/posts` using the `http` package. It awaits the response, requires HTTP 200, decodes the JSON array, and converts each map into a `Post` with `Post.fromJson` in `lib/post.dart`. `lib/main.dart` stores the future once in `initState`; `FutureBuilder` shows a spinner while waiting, Retry on failure, or a separated list of post IDs, titles and bodies. Refresh replaces the stored future.

The Send button serializes `Post(userId: 1, title: 'Hello from Flutter', body: 'My first POST')` through `toJson` and `jsonEncode`, then POSTs `/posts` with the JSON content-type header. The service requires HTTP 201 and parses the response; the screen shows the returned ID in a snackbar. Both operations have a ten-second timeout.

## Verify

```sh
dart format --output=none --set-exit-if-changed lib test integration_test test_driver
flutter analyze
flutter test
flutter drive -d DEVICE_ID --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart
```

The last command uses a running iOS simulator, makes real API requests, captures the three required PNG screenshots into `submission/`, and records HTTP evidence in `docs/live_verification.json`. It deliberately holds the first real response long enough to capture the loading state. Its offline check injects a client failure; it does not disable the computer's network. Its invalid-route check really requests `/postsXYZ`, then restores `/posts`.

## Files

- `lib/post.dart`: immutable model and JSON mapping.
- `lib/api_service.dart`: GET/POST, status checks and timeout.
- `lib/main.dart`: loading/error/empty/list states, refresh, Retry and Send.
- `test/`: model, HTTP contract and widget behavior tests.
- `integration_test/` and `test_driver/`: live verification and screenshots.
- `docs/REQUIREMENTS.md`: numbered source checklist.
- `docs/STUDY_NOTES.md`: explanations of the six wrap-up questions.
- `submission/`: instructor-facing repository link, AI disclosure and screenshots.

## Choices and fixes

The app follows the handout's file names, model, endpoints, sample payload, list layout and FutureBuilder pattern. It adds an empty state, a desktop-friendly refresh button, a POST timeout, a disabled Send button during submission, mounted checks and explicit HTTP-client cleanup. The service accepts a client for deterministic error tests, as recommended by the http package documentation.

The handout's expression-bodied `setState` callback returns the assigned Future, which fails Flutter's debug assertion. It is replaced with a block-bodied callback. Refresh catches the same failure already displayed by FutureBuilder so callback exceptions do not escape.

## Sources

- [Lab handout](https://moodle.kinneret.ac.il/pluginfile.php/129085/mod_resource/content/1/Lab2_flutter-api-lab.html)
- [Moodle assignment](https://moodle.kinneret.ac.il/mod/assign/view.php?id=92971)
- [JSONPlaceholder official documentation](https://jsonplaceholder.typicode.com/)
- [http package documentation](https://pub.dev/packages/http)
