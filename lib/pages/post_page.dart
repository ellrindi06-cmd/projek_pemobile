
import 'package:flutter/material.dart';

import '../models/post.dart';
import '../services/post_repository.dart';
import '../utils/app_colors.dart';
import 'post_detail_page.dart';
import 'create_post_page.dart';

class PostsPage extends StatefulWidget {
  const PostsPage({super.key});

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  final _repository = PostRepository();

  late Future<PostsResult> _futurePosts;

  String _query = '';
  int _pendingCount = 0;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();

    _futurePosts = _repository.loadPosts();
    _refreshPendingCount();
  }

  // Memperbarui jumlah draf yang belum disinkronkan.
  Future<void> _refreshPendingCount() async {
    try {
      final count = await _repository.pendingCount();

      if (!mounted) return;

      setState(() {
        _pendingCount = count;
      });
    } catch (_) {
      // Jumlah draf gagal diperbarui.
    }
  }

  // Memuat ulang data postingan.
  Future<void> _reload() async {
    if (!mounted) return;

    final newFuture = _repository.loadPosts();

    setState(() {
      _futurePosts = newFuture;
    });

    // Menunggu pemuatan data selesai.
    // Error tetap ditampilkan oleh FutureBuilder.
    try {
      await newFuture;
    } catch (_) {
      // Error ditangani oleh FutureBuilder.
    }

    await _refreshPendingCount();
  }

  // Menyinkronkan draf yang tersimpan di SQLite.
  Future<void> _syncDrafts() async {
    if (_isSyncing || _pendingCount == 0) return;

    setState(() {
      _isSyncing = true;
    });

    try {
      final syncedCount = await _repository.syncDrafts();

      if (!mounted) return;

      // Memuat ulang data dan jumlah draf.
      await _reload();

      if (!mounted) return;

      final remaining = _pendingCount;

      String message;

      if (remaining == 0) {
        message = '$syncedCount draf berhasil disinkronkan.';
      } else if (syncedCount > 0) {
        message =
            '$syncedCount draf berhasil disinkronkan. '
            '$remaining draf masih menunggu.';
      } else {
        message =
            'Belum ada draf berhasil disinkronkan. '
            'Periksa koneksi internet.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              remaining == 0 ? Colors.green : Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      await _refreshPendingCount();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sinkronisasi gagal: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 600;

        return Scaffold(
          backgroundColor: AppColors.background,

          // APP BAR
          appBar: AppBar(
            title: const Text('Data Cloud'),
            centerTitle: true,
            actions: [
              if (_pendingCount > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Center(
                    child: Badge(
                      label: Text('$_pendingCount'),
                      child: const Icon(
                        Icons.cloud_upload_outlined,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // BODY
          body: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isTablet ? 750 : double.infinity,
              ),
              child: Column(
                children: [
                  // KOLOM PENCARIAN
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      isTablet ? 20 : 16,
                      12,
                      isTablet ? 20 : 16,
                      4,
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Cari berdasarkan judul',
                        filled: true,
                        fillColor: Theme.of(context).cardColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _query = value.trim().toLowerCase();
                        });
                      },
                    ),
                  ),

                  // INFORMASI DRAF PENDING
                  if (_pendingCount > 0)
                    Container(
                      margin: const EdgeInsets.fromLTRB(
                        16,
                        12,
                        16,
                        4,
                      ),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.orange.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cloud_upload_outlined,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Ada $_pendingCount draf yang belum disinkronkan.',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed:
                                _isSyncing ? null : _syncDrafts,
                            child: _isSyncing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Sinkronkan'),
                          ),
                        ],
                      ),
                    ),

                  // DAFTAR POSTINGAN
                  Expanded(
                    child: FutureBuilder<PostsResult>(
                      future: _futurePosts,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          );
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.cloud_off,
                                    size: 55,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Gagal mengambil data',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${snapshot.error}',
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: _reload,
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Coba Lagi'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final result = snapshot.data;

                        if (result == null || result.posts.isEmpty) {
                          return const Center(
                            child: Text('Data kosong'),
                          );
                        }

                        // FILTER PENCARIAN LOKAL
                        final List<Post> posts =
                            result.posts.where((post) {
                          return post.title
                              .toLowerCase()
                              .contains(_query);
                        }).toList();

                        return Column(
                          children: [
                            // BANNER MODE OFFLINE
                            if (result.fromCache)
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.fromLTRB(
                                  16,
                                  12,
                                  16,
                                  4,
                                ),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.cloud_off,
                                      color: Colors.orange,
                                    ),
                                    SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Mode offline: menampilkan data tersimpan.',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // HASIL PENCARIAN
                            Expanded(
                              child: posts.isEmpty
                                  ? Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: Text(
                                          'Tidak ada hasil untuk "$_query"',
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    )
                                  : RefreshIndicator(
                                      color: AppColors.primary,
                                      onRefresh: _reload,
                                      child: ListView.builder(
                                        physics:
                                            const AlwaysScrollableScrollPhysics(),
                                        padding: EdgeInsets.all(
                                          isTablet ? 16 : 12,
                                        ),
                                        itemCount: posts.length,
                                        itemBuilder: (context, index) {
                                          final post = posts[index];

                                          return Card(
                                            margin: const EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                            elevation: 2,
                                            child: ListTile(
                                              contentPadding:
                                                  const EdgeInsets.all(12),
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        PostDetailPage(
                                                      post: post,
                                                    ),
                                                  ),
                                                );
                                              },
                                              leading: CircleAvatar(
                                                radius: 20,
                                                backgroundColor:
                                                    AppColors.primary,
                                                child: Text(
                                                  '${post.id}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                              title: Text(
                                                post.title,
                                                maxLines: 2,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              subtitle: Padding(
                                                padding:
                                                    const EdgeInsets.only(
                                                  top: 6,
                                                ),
                                                child: Text(
                                                  post.body,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // TOMBOL BUAT POST
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.add),
            label: const Text('Buat Post'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreatePostPage(),
                ),
              );

              if (!mounted) return;

              if (result == true) {
                await _reload();
              }
            },
          ),
        );
      },
    );
  }
}