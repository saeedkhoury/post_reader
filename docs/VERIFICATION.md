# Requirement-by-requirement verification

Verified 2026-12-08. H = [lab handout](https://moodle.kinneret.ac.il/pluginfile.php/129085/mod_resource/content/1/Lab2_flutter-api-lab.html); M = [Moodle submission](https://moodle.kinneret.ac.il/mod/assign/view.php?id=92971).

| # | Source | Implementation / artifact | Verification / outcome |
|---|---|---|---|
| 1 | H Setup 1 | Existing post_reader starter retained | Flutter doctor: no issues; iPhone 18 Pro simulator live test passed |
| 2 | H Setup 2 | pubspec.yaml: http 1.6.0 | Dependency installation passed |
| 3 | H Setup 3 | android/app/src/main/AndroidManifest.xml | INTERNET permission above application inspected; Android runtime not exercised |
| 4 | H Setup 4 | lib/post.dart, lib/api_service.dart | Present; analysis passed |
| 5 | H Part 1 | integration_test/app_test.dart | Real /posts/1 HTTP 200 with id 1; /posts HTTP 200 with 100 entries |
| 6 | H Part 2 | lib/post.dart immutable fields and const constructor | Model tests passed |
| 7 | H Part 2 and AI check | fromJson/toJson | Exact fields/types compared to sample; nullable ID and omitted outgoing ID tested |
| 8 | H Part 3 | ApiService.fetchPosts | GET endpoint/method contract test and real simulator request passed |
| 9 | H Part 3 | Status check; default 10-second timeout | 404/500 and timeout tests passed |
| 10 | H Part 3 | jsonDecode and Post.fromJson mapping | Model tests and live 100-item list assertion passed |
| 11 | H Part 3 Try it | Integration client temporarily requests /postsXYZ | Real HTTP 404 displayed; subsequent /posts HTTP 200 confirms restoration |
| 12 | H Part 4 | PostListScreen; initState stores future | Rebuild test confirms no repeated request |
| 13 | H Part 4 and captions | FutureBuilder spinner/error/list | Widget tests, live integration and screenshots passed |
| 14 | H Part 4 sample | ListView.separated, CircleAvatar, title/body truncation | Code and screenshot inspection passed; 199 list children = 100 rows + 99 separators |
| 15 | H Part 4 | _refresh and Retry | Pull gesture, failed refresh and Retry tests passed; live refresh and recovery passed |
| 16 | H Part 4 Try it | Offline ClientException displays error | Injected offline failure tested in widgets and simulator; physical Wi-Fi was not disabled |
| 17 | H Part 5 | ApiService.createPost | Method, endpoint, JSON body and header contract assertions passed; live POST passed |
| 18 | H Part 5 | Require 201, parse returned Post, show error snackbar | Service/widget tests passed; live HTTP 201 recorded |
| 19 | H Part 5 | Send FAB with exact sample payload | Live Created post #101; submission/03_created_post.png inspected |
| 20 | H Part 5 note | Created post is not appended locally | Widget test verifies unchanged list; README explains simulated persistence |
| 21 | H Wrap-up | Public repository link in submission/Lab2_APIs.txt | Public GitHub remote verified; main matches local commit |
| 22 | H Wrap-up | submission/01_loading.png, 02_post_list.png, 03_created_post.png | Three actual simulator screenshots visually inspected; first real response held briefly for spinner capture |
| 23 | H Wrap-up | submission/Lab2_APIs.txt | Exactly two sentences disclose generated work and actual fixes |
| 24 | H Wrap-up | docs/STUDY_NOTES.md | All six questions answered as AI-assisted study material for student review |
| 25 | M form | Four submission files | About 1.3 MB total, below 20 files / 750 MB; Moodle upload pending because Safari repeatedly changed pages during interaction |
| 26 | H optional challenge | Not implemented | Explicitly optional; no AI provider/key needed for core lab |

## Checks

- `flutter pub get`: passed.
- `dart format --output=none --set-exit-if-changed lib test integration_test test_driver`: passed.
- `flutter analyze`: passed, no issues.
- `flutter test`: 12 tests passed.
- `flutter drive -d FD4BD767-DEF0-489E-8443-5A86A2097C94 --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart`: passed on iPhone 18 Pro simulator.
- Live HTTP evidence: `docs/live_verification.json` (GET 200, POST 201, GET refresh 200, invalid GET 404, recovered GET 200).
- `git diff --cached --check`: passed.

Initial failures were corrected: refresh setState returned a Future (fixed with a block callback), and integration-test lint required braces (fixed). Xcode automatically retried a concurrent-build lock and then built successfully. No remaining test failures.

Code review checked endpoint/payload consistency, nullable model ID, future caching, explicit error propagation, mounted checks after await, duplicate POST protection, HTTP client ownership and cleanup, and absence of credentials in submitted files. No archive is required by either source, so the four required artifacts are supplied directly.

`flutter build web` also passed (including the Wasm dry run). Web compilation was verified; interactive live flows were exercised on iOS.

The normal `lib/main.dart` app was also built and launched successfully on the iPhone 18 Pro simulator with `flutter run --no-resident`. The public GitHub repository is published and its branch head was checked against the local commit. Working tree was clean before this documentation update. No Moodle upload or final submission has been confirmed yet; browser interaction is waiting for the user to leave Safari available.
