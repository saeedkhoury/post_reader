# Lab understanding — review before class

These explanations were prepared with AI assistance. Read them, try the app, and express the answers in your own words in class.

1. **Why Future<List<Post>>?** The HTTP response arrives later. A Future represents that eventual list; await lets the function resume when the response arrives without blocking the app's UI.
2. **Why not fetch in build?** Flutter can call build many times. Fetching there would repeat network calls during ordinary rebuilds. Storing the future in initState sends the initial request once; refresh explicitly replaces it.
3. **What does jsonDecode return?** For `/posts`, it returns a list whose elements are JSON maps. Post.fromJson converts those untyped field lookups into typed Post objects, so the rest of the app can safely use post.title and post.body.
4. **Which three states?** Waiting displays a spinner; failure displays an error and Retry; completion with data displays the list. This app also handles an empty successful list.
5. **200 versus 201?** Both mean success. 200 means the GET succeeded and returned existing data. 201 means the server accepted creation of a resource. JSONPlaceholder simulates that creation and returns ID 101 without persisting it.
6. **Why protect an AI key?** A key committed to Git is exposed to repository readers and history. Even a key supplied with dart-define can be extracted from a shipped app. A production app should call its own backend, which keeps the provider key on the server.

The Part 1 JSON fields map to int userId, int id, String title and String body. Our model makes id nullable because a locally constructed post has no server ID yet. The generated model was compared against the handout and these exact types and keys are covered by tests. toJson omits id because the server assigns it.

The `/postsXYZ` exercise checks that HTTP 404 becomes an exception in ApiService, which FutureBuilder displays on screen. Retry must create a new future; merely rebuilding the old failed future would not retry the network request.
