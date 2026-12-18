
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/post_repository.dart';
import '../state/account_state.dart';
import '../utils/app_colors.dart';

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  final _repo = PostRepository();

  bool _isSending = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  // Mengirim post atau menyimpannya sebagai draf offline.
  Future<void> _submit() async {
    if (_isSending) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSending = true;
    });

    try {
      final created = await _repo.submitOrSaveDraft(
        _titleController.text.trim(),
        _bodyController.text.trim(),
      );

      if (!mounted) return;

      // Mencatat aktivitas pengguna.
      context.read<AccountState>().recordActivity(
        created != null
            ? 'Membuat post (id ${created.id})'
            : 'Menyimpan draf post (offline)',
      );

      // Menampilkan hasil pengiriman.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            created != null
                ? 'Berhasil (201). Post dibuat dengan id ${created.id}.'
                : 'Tidak ada koneksi. Post disimpan sebagai draf lokal.',
          ),
          backgroundColor:
              created != null ? Colors.green : Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Kembali ke halaman Data Cloud.
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan post: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // APP BAR
      appBar: AppBar(
        title: const Text(
          'Buat Post',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.background,
        elevation: 0,
      ),

      // BODY
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 85,
                        height: 85,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(
                          Icons.edit_note_rounded,
                          size: 48,
                          color: AppColors.primary,
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Buat Postingan Baru',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Bagikan tulisan dan ceritamu kepada semua orang.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // LABEL JUDUL
                const Text(
                  'Judul Postingan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // INPUT JUDUL
                TextFormField(
                  controller: _titleController,
                  enabled: !_isSending,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 100,
                  decoration: InputDecoration(
                    hintText: 'Masukkan judul postingan',
                    prefixIcon: const Icon(
                      Icons.title,
                      color: AppColors.primary,
                    ),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if ((value?.trim().length ?? 0) < 3) {
                      return 'Judul minimal 3 karakter';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // LABEL ISI
                const Text(
                  'Isi Postingan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // INPUT ISI
                TextFormField(
                  controller: _bodyController,
                  enabled: !_isSending,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 7,
                  maxLength: 2000,
                  decoration: InputDecoration(
                    hintText: 'Tuliskan isi postinganmu di sini...',
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if ((value?.trim().length ?? 0) < 10) {
                      return 'Isi minimal 10 karakter';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 30),

                // TOMBOL KIRIM
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isSending ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSending
                        ? const SizedBox(
                            height: 23,
                            width: 23,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.send_rounded),
                              SizedBox(width: 10),
                              Text(
                                'Kirim Postingan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                // INFORMASI
                Center(
                  child: Text(
                    'Pastikan judul dan isi postingan sudah benar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}