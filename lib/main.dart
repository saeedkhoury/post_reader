import 'package:flutter/material.dart';

import 'api_service.dart';
import 'post.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Post Reader',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
    ),
    home: const PostListScreen(),
  );
}

class PostListScreen extends StatefulWidget {
  const PostListScreen({super.key, this.api});
  // Tests may supply a service; the screen owns only the service it creates.
  final ApiService? api;

  @override
  State<PostListScreen> createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  late final ApiService _api;
  late Future<List<Post>> _postsFuture;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? ApiService();
    _postsFuture = _api.fetchPosts();
  }

  @override
  void dispose() {
    if (widget.api == null) _api.close();
    super.dispose();
  }

  Future<void> _refresh() async {
    final future = _api.fetchPosts();
    setState(() {
      _postsFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // FutureBuilder displays this error; the refresh callback must also finish.
    }
  }

  Future<void> _sendPost() async {
    setState(() => _sending = true);
    try {
      final created = await _api.createPost(
        const Post(
          userId: 1,
          title: 'Hello from Flutter',
          body: 'My first POST',
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Created post #${created.id}')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $error')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Post Reader'),
      actions: [
        IconButton(
          onPressed: _refresh,
          tooltip: 'Refresh posts',
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder<List<Post>>(
      future: _postsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Loading posts'),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        final posts = snapshot.data!;
        return RefreshIndicator(
          onRefresh: _refresh,
          child: posts.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text(
                          'No posts available. Pull down to refresh.',
                        ),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: posts.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => ListTile(
                    leading: CircleAvatar(child: Text('${posts[i].id}')),
                    title: Text(
                      posts[i].title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      posts[i].body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
        );
      },
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: _sending ? null : _sendPost,
      tooltip: _sending ? 'Sending post' : 'Send post',
      child: _sending
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(semanticsLabel: 'Sending post'),
            )
          : const Icon(Icons.send),
    ),
  );
}
