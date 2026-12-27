import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nav_bars/models/post_icons.dart';
import 'package:nav_bars/models/post_model.dart';
import 'package:nav_bars/services/supabase_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Zastępuje Supabase w wersji demo. Dane zostają w pamięci przeglądarki.
class DemoService implements SupabaseService {
  DemoService._();

  static final DemoService instance = DemoService._();

  static const String email = 'demo@deepspace.app';
  static const String password = 'demo-kosmos';
  static const String _storageKey = 'deep-space-demo';
  static const String _botId = 'u-nova';

  /// Po jakim czasie inny użytkownik polubi nowy post.
  static Duration reactionDelay = const Duration(seconds: 3);

  final _changes = StreamController<void>.broadcast();
  late SharedPreferences _prefs;

  List<Map<String, dynamic>> _posts = [];
  Map<String, Set<String>> _likes = {};
  Map<String, Map<String, dynamic>> _users = {};
  String? _currentUserId;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final saved = _prefs.getString(_storageKey);
    if (saved == null) {
      _seed();
      return;
    }
    try {
      final data = jsonDecode(saved) as Map<String, dynamic>;
      _posts = (data['posts'] as List).cast<Map<String, dynamic>>();
      _likes = (data['likes'] as Map<String, dynamic>)
          .map((id, users) => MapEntry(id, Set<String>.from(users as List)));
      _users = (data['users'] as Map<String, dynamic>).cast<String, Map<String, dynamic>>();
      _currentUserId = data['current'] as String?;
    } catch (_) {
      _seed();
    }
  }

  Future<void> reset() async {
    await _prefs.remove(_storageKey);
    _seed();
    _changes.add(null);
  }

  void _seed() {
    final now = DateTime.now().toUtc();
    Map<String, dynamic> post(int n, String author, String title, String text, IconData icon,
            Color color, Duration age, {String? image}) =>
        {
          'id': 'p-$n',
          'title': title,
          'subtitle': text,
          'icon_code': icon.codePoint,
          'font_family': 'MaterialIcons',
          'color_value': color.toARGB32(),
          'author_id': author,
          'author_email': _users[author]!['email'],
          'image_url': image,
          'created_at': now.subtract(age).toIso8601String(),
        };

    _users = {
      'u-demo': {'email': email, 'data': <String, dynamic>{'display_name': 'Astronauta'}},
      _botId: {'email': 'nova@deepspace.app', 'data': <String, dynamic>{}},
      'u-orion': {'email': 'orion@deepspace.app', 'data': <String, dynamic>{}},
    };
    _currentUserId = null;
    _posts = [
      post(1, _botId, 'Mgławica nad miastem', 'Trzy godziny naświetlania i w końcu widać kolory.',
          postIcons[1], Colors.purple, const Duration(minutes: 18),
          image: Uri.base.resolve('demo/mglawica.png').toString()),
      post(2, 'u-demo', 'Pierwszy post z orbity',
          'Możesz go usunąć: przesuń kartę w lewo albo kliknij ikonę kosza.', postIcons[5],
          Colors.teal, const Duration(hours: 2)),
      post(3, 'u-orion', 'Deszcz meteorów w piątek',
          'Najlepiej patrzeć po północy, z dala od świateł miasta.', postIcons[2], Colors.orange,
          const Duration(hours: 7)),
      post(4, _botId, 'Uwaga na burzę słoneczną', 'Nawigacja może dziś wariować. Weźcie papierową mapę.',
          postIcons[4], Colors.red, const Duration(days: 1)),
    ];
    _likes = {
      'p-1': {'u-orion', 'u-demo'},
      'p-2': {_botId},
      'p-3': {_botId},
      'p-4': {},
    };
  }

  Future<void> _save() async {
    _changes.add(null);
    await _prefs.setString(
      _storageKey,
      jsonEncode({
        'posts': _posts,
        'likes': _likes.map((id, users) => MapEntry(id, users.toList())),
        'users': _users,
        'current': _currentUserId,
      }),
    );
  }

  /// Wysyła bieżącą wartość od razu, a potem po każdej zmianie, tak jak stream z Supabase.
  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  // --- KONTO ---
  @override
  User? get currentUser {
    final id = _currentUserId;
    final user = _users[id];
    if (id == null || user == null) return null;
    return User(
      id: id,
      appMetadata: const {},
      userMetadata: user['data'] as Map<String, dynamic>,
      aud: 'authenticated',
      createdAt: '',
      email: user['email'] as String,
    );
  }

  AuthResponse _session() => AuthResponse(
        session: Session(accessToken: 'demo', tokenType: 'bearer', user: currentUser!),
      );

  @override
  Future<AuthResponse> signIn(String email, String password) async {
    final id = _users.entries.where((e) => e.value['email'] == email).firstOrNull?.key;
    // Hasła nie są zapisywane, dlatego nowe konta przyjmują dowolne.
    if (id == null || (email == DemoService.email && password != DemoService.password)) {
      throw const AuthException('Invalid login credentials', code: 'invalid_credentials');
    }
    _currentUserId = id;
    await _save();
    return _session();
  }

  @override
  Future<AuthResponse> signUp(String email, String password) async {
    if (_users.values.any((user) => user['email'] == email)) {
      throw const AuthException('User already registered', code: 'user_already_exists');
    }
    final id = 'u-${DateTime.now().microsecondsSinceEpoch}';
    _users[id] = {'email': email, 'data': <String, dynamic>{}};
    _currentUserId = id;
    await _save();
    return _session();
  }

  @override
  Future<void> signOut() async {
    _currentUserId = null;
    await _save();
  }

  @override
  Future<void> updatePassword(String password) async {}

  @override
  Future<void> updateProfile({String? avatarUrl, String? displayName}) async {
    final data = _users[_currentUserId]!['data'] as Map<String, dynamic>;
    if (avatarUrl != null) data['avatar_url'] = avatarUrl;
    if (displayName != null) data['display_name'] = displayName;
    await _save();
  }

  // --- POSTY ---
  @override
  Stream<List<PostModel>> getPosts() => _watch(() => _posts.map(PostModel.fromJson).toList());

  @override
  Future<void> addPost({
    required String title,
    required String subtitle,
    required int iconCode,
    required String fontFamily,
    required int colorValue,
    required String authorId,
    required String authorEmail,
    String? imageUrl,
  }) async {
    final id = 'p-${DateTime.now().microsecondsSinceEpoch}';
    _posts.insert(0, {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'icon_code': iconCode,
      'font_family': fontFamily,
      'color_value': colorValue,
      'author_id': authorId,
      'author_email': authorEmail,
      'image_url': imageUrl,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
    _likes[id] = {};
    await _save();
    Timer(reactionDelay, () {
      if (_likes[id]?.add(_botId) ?? false) _save();
    });
  }

  @override
  Future<void> deletePost(String id, String? imageUrl) async {
    _posts.removeWhere((post) => post['id'] == id);
    _likes.remove(id);
    await _save();
  }

  @override
  Future<String> uploadImage(XFile image, {String bucket = 'posts'}) async {
    final bytes = await image.readAsBytes();
    if (bytes.length > 1024 * 1024) {
      throw const StorageException('W demo zdjęcie może mieć najwyżej 1 MB.');
    }
    return 'data:${image.mimeType ?? 'image/jpeg'};base64,${base64Encode(bytes)}';
  }

  // --- POLUBIENIA ---
  @override
  Future<void> toggleLike(String postId) async {
    final userId = _currentUserId;
    final likes = _likes[postId];
    if (userId == null || likes == null) return;
    if (!likes.remove(userId)) likes.add(userId);
    await _save();
  }

  @override
  Stream<int> getLikesCount(String postId) => _watch(() => _likes[postId]?.length ?? 0);

  @override
  Stream<bool> isPostLiked(String postId) =>
      _watch(() => _likes[postId]?.contains(_currentUserId) ?? false);
}
