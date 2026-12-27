import 'package:flutter/material.dart';
import 'package:nav_bars/classes/post_class.dart';
import 'package:nav_bars/l10n/app_localizations.dart';
import 'package:nav_bars/models/post_model.dart';
import 'package:nav_bars/services/error_message.dart';
import 'package:nav_bars/services/supabase_service.dart';
import 'package:nav_bars/widgets/add_post_dialog.dart';
import 'package:nav_bars/widgets/custom_card_widget.dart';

class MainScreen extends StatefulWidget {
  final ValueNotifier<int>? addPostTrigger;
  final ValueNotifier<int>? refreshTrigger;
  const MainScreen({super.key, this.addPostTrigger, this.refreshTrigger});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final ScrollController _scrollController = ScrollController();

  late Stream<List<PostModel>> _postsStream;
  int _refreshKey = 0;

  @override
  void initState() {
    super.initState();
    _postsStream = _supabaseService.getPosts();
    widget.addPostTrigger?.addListener(_showAddPostDialog);
    widget.refreshTrigger?.addListener(_refreshPosts);
  }

  void _refreshPosts() {
    setState(() {
      _refreshKey++;
      _postsStream = _supabaseService.getPosts();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    widget.addPostTrigger?.removeListener(_showAddPostDialog);
    widget.refreshTrigger?.removeListener(_refreshPosts);
    super.dispose();
  }

  Future<void> _addPost(Post post) async {
    final user = _supabaseService.currentUser;
    if (user == null) return;

    try {
      String? imageUrl;
      if (post is PostWithImage && post.imageFile != null) {
        imageUrl = await _supabaseService.uploadImage(post.imageFile!);
      }

      await _supabaseService.addPost(
        title: post.title,
        subtitle: post.subtitle,
        iconCode: post.icon.codePoint,
        fontFamily: post.icon.fontFamily ?? 'MaterialIcons',
        colorValue: post.iconColor.toARGB32(),
        authorId: user.id,
        authorEmail: user.email ?? 'Nieznany',
        imageUrl: imageUrl,
      );
      _refreshPosts(); // <--- WYMUSZENIE ODŚWIEŻENIA
    } catch (e) {
      _showError(e);
    }
  }

  void _showError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMessage(error, AppLocalizations.of(context)!))),
    );
  }

  Future<bool> _confirmDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deletePost),
        content: Text(l10n.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    return confirm ?? false;
  }

  Future<void> _deletePost(PostModel post) async {
    try {
      await _supabaseService.deletePost(post.id, post.imageUrl);
    } catch (e) {
      _showError(e);
    }
    if (mounted) _refreshPosts(); // <--- WYMUSZENIE ODŚWIEŻENIA
  }

  void _showAddPostDialog() {
    showDialog(
      context: context,
      builder: (context) => AddPostDialog(
        onAdd: (post) {
          _addPost(post);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark 
                    ? [const Color(0xFF020617), const Color(0xFF0F172A)]
                    : [const Color(0xFFF8FAFC), const Color(0xFFE2E8F0)],
              ),
            ),
          ),
          // Blur Circles
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
              ),
            ),
          ),
          
          // Posts List
          StreamBuilder<List<PostModel>>(
            key: ValueKey(_refreshKey), // <--- TO ZMUSI FLUTTERA DO ODŚWIEŻENIA
            stream: _postsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('${l10n.error}: ${snapshot.error}'));
              }

              final posts = snapshot.data ?? [];

              if (posts.isEmpty) {
                return _buildEmptyState(l10n);
              }

              return RefreshIndicator(
                onRefresh: () async {
                  _refreshPosts();
                },
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true, // Pokaż pasek przy przewijaniu
                  radius: const Radius.circular(10),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    physics: const AlwaysScrollableScrollPhysics(), // Ważne dla RefreshIndicator
                    itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    final isOwner = post.authorId == _supabaseService.currentUser?.id;

                    return Dismissible(
                      key: ValueKey(post.id),
                      direction: isOwner ? DismissDirection.endToStart : DismissDirection.none,
                      confirmDismiss: (direction) => _confirmDelete(),
                      onDismissed: (direction) => _deletePost(post),
                      background: isOwner ? _buildDeleteBackground() : null,
                      child: CustomCardWidget(
                        post: post,
                        onDeletePressed: isOwner
                            ? () async {
                                if (await _confirmDelete()) await _deletePost(post);
                              }
                            : null,
                      ),
                    );
                  },
                ),
              ),
            );
          },
          ),
        ],
      ),
      // Odsunięty od dołu, bo inaczej chowa się pod paskiem nawigacji.
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: FloatingActionButton(
          onPressed: _showAddPostDialog,
          shape: const CircleBorder(),
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurface;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.rocket_launch_rounded, size: 80, color: color.withValues(alpha: 0.1)),
          const SizedBox(height: 24),
          Text(
            l10n.emptySpace,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color.withValues(alpha: 0.7)),
          ),
          Text(l10n.addFirstPost, style: TextStyle(color: color.withValues(alpha: 0.5))),
        ],
      ),
    );
  }

  Widget _buildDeleteBackground() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(28),
      ),
      child: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
    );
  }
}
