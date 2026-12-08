# Lab2_APIs requirement checklist

Sources read on 2026-12-08:
- H: https://moodle.kinneret.ac.il/pluginfile.php/129085/mod_resource/content/1/Lab2_flutter-api-lab.html (all visible sections, code samples, captions, wrap-up checklist).
- M: https://moodle.kinneret.ac.il/mod/assign/view.php?id=92971 and Add submission form. Due 12 December 2026, 23:59. File upload only; maximum 20 files, 750 MB. No required filenames, archive, or additional rubric displayed.

| # | Requirement | Source | Planned verification |
|---|---|---|---|
| 1 | Use post_reader Flutter project and working target | H Setup 1 | Preserve starter; flutter doctor, run app |
| 2 | Add http dependency | H Setup 2, checklist | pub get, analysis |
| 3 | Android INTERNET permission above application | H Setup 3 | Inspect main manifest |
| 4 | lib/post.dart and lib/api_service.dart | H Setup 4 | File inspection |
| 5 | Inspect /posts/1 object and /posts array of 100 | H Part 1 | Live requests; field/count assertions |
| 6 | Post: final int userId, nullable int id, String title/body, const constructor | H Part 2 | Model tests |
| 7 | fromJson exact keys/types; toJson omits server-assigned id | H Part 2 | Model tests; compare generated model with sample |
| 8 | fetchPosts Future<List<Post>>, async/await GET https://jsonplaceholder.typicode.com/posts | H Part 3 | Request contract test and live API |
| 9 | Ten-second timeout; reject non-200 status with code in error | H Part 3 | Timeout/error tests |
| 10 | jsonDecode array and map to typed Post list | H Part 3 | Model/service tests |
| 11 | Exercise /postsXYZ failure and restore /posts | H Part 3 Try it | Live invalid endpoint probe and final endpoint inspection |
| 12 | Post Reader StatefulWidget; cache future in initState, never fetch in build | H Part 4 | Rebuild test, code inspection |
| 13 | FutureBuilder handles spinner, error with Retry, data | H Part 4, mockup captions | Widget tests, live run, screenshots |
| 14 | ListView.separated with ID avatar, one-line title, two-line body and ellipses | H Part 4 sample | Widget inspection and screenshot |
| 15 | Pull-to-refresh and Retry trigger new fetches | H Part 4 | Gesture/retry tests and live flow |
| 16 | Exercise network failure | H Part 4 Try it | Controlled offline client test; live UI if target supports it |
| 17 | createPost Future<Post>: POST /posts, JSON body and Content-Type application/json; charset=UTF-8 | H Part 5 | Contract test and live POST |
| 18 | Require 201, decode created Post; show errors | H Part 5 | Status tests and UI tests |
| 19 | Send FAB posts userId 1, Hello from Flutter, My first POST; snackbar Created post #101 | H Part 5 | Live send and screenshot |
| 20 | Do not append fake-created post to fetched list | H Part 5 note | UI tests; explain API persistence |
| 21 | Submit Git repository link | H Wrap-up | Verify remote contains final code |
| 22 | Three screenshots: loading, post list, Created post message | H Wrap-up | Capture actual app and inspect images |
| 23 | Two sentences describing AI assistance and fixes | H Wrap-up | Submission text review |
| 24 | Explain six understanding questions | H Wrap-up | Study notes with answers for student review |
| 25 | Upload required files within limits | M form | Verify saved submission and filenames |
| 26 | OPTIONAL: Ask AI screen, TextField, Send, answer; provider docs; AiService.ask Future<String>, authenticated JSON POST; loading/error/answer; runtime AI_API_KEY; AI-answer screenshot | H Challenge, explicitly optional in final checklist | Not included in core submission; no provider/key supplied |

Implementation will stay close to the handout. Small additions: empty state, POST timeout, duplicate-send prevention, and handling refresh failures without uncaught callback errors. Test injection will preserve the default assigned endpoint. No core API key is needed.
