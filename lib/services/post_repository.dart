import '../models/draft.dart';
import '../models/post.dart';
import '../storage/database_helper.dart';
import 'api_service.dart';

class PostsResult {
  final List<Post> posts;
  final bool fromCache;

  const PostsResult({required this.posts, required this.fromCache});
}

class PostRepository {
  PostRepository({ApiService? api, DatabaseHelper? db})
    : _api = api ?? ApiService(),
      _db = db ?? DatabaseHelper.instance;

  final ApiService _api;
  final DatabaseHelper _db;

  // Mengambil data dari API atau cache lokal.
  Future<PostsResult> loadPosts() async {
    try {
      // Mengambil data terbaru dari server.
      final posts = await _api.fetchPosts();

      // Memperbarui cache lokal.
      // Jika penyimpanan cache gagal, data API tetap digunakan.
      try {
        await _db.replaceCachedPosts(posts);
      } catch (_) {
        // Cache gagal diperbarui, tetapi data API tetap tersedia.
      }

      return PostsResult(posts: posts, fromCache: false);
    } catch (e) {
      // Jika API gagal, gunakan cache SQLite.
      final cached = await _db.getCachedPosts();

      if (cached.isEmpty) {
        rethrow;
      }

      return PostsResult(posts: cached, fromCache: true);
    }
  }

  // Mengirim post ke server.
  // Jika gagal, simpan sebagai draf lokal.
  Future<Post?> submitOrSaveDraft(String title, String body) async {
    try {
      return await _api.createPost(title, body);
    } catch (e) {
      // Simpan post sebagai draf jika pengiriman gagal.
      await _db.insertDraft(
        Draft(
          title: title,
          body: body,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );

      return null;
    }
  }

  // Menghitung jumlah draf yang belum disinkronkan.
  Future<int> pendingCount() async {
    return _db.countPendingDrafts();
  }

  // Mengirim ulang draf yang masih pending.
  Future<int> syncDrafts() async {
    final drafts = await _db.getPendingDrafts();

    var count = 0;

    for (final draft in drafts) {
      // Pastikan draf memiliki ID database.
      if (draft.id == null) {
        continue;
      }

      // Kirim draf ke server.
      await _api.createPost(draft.title, draft.body);

      // Tandai sebagai berhasil disinkronkan.
      await _db.markDraftSynced(draft.id!);

      count++;
    }
    return count;
  }
}
