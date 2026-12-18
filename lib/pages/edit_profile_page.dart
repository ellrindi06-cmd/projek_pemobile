import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nimController;
  late final TextEditingController nameController;
  late final String email;
  late final TextEditingController ageController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    final user = context.read<AccountState>().currentUser!;

    nimController = TextEditingController(text: user.nim);
    nameController = TextEditingController(text: user.name);
    email = user.email;
    ageController = TextEditingController(text: user.age.toString());
  }

  @override
  void dispose() {
    nimController.dispose();
    nameController.dispose();
    ageController.dispose();

    super.dispose();
  }

  void saveProfile() {
    if (!formKey.currentState!.validate()) return;

    context.read<AccountState>().updateProfile(
      name: nameController.text.trim(),
      age: int.parse(ageController.text.trim()),
    );

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Form(
          key: formKey,

          child: Column(
            children: [
              // Input NIM.
              TextFormField(
                controller: nimController,

                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';

                  if (text.isEmpty) {
                    return 'NIM wajib diisi';
                  }

                  if (!RegExp(r'^\d{9,}$').hasMatch(text)) {
                    return 'NIM minimal 9 digit angka';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Input nama lengkap.
              TextFormField(
                controller: nameController,
                key: const Key('edit_name'),
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                initialValue: email,
                enabled: false,
                decoration: const InputDecoration(
                  labelText: 'Email (identitas login)',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              // Input usia.
              TextFormField(
                controller: ageController,
                key: const Key('edit_age'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Usia',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  final age = int.tryParse(value?.trim() ?? '');

                  if (age == null) {
                    return 'Usia harus berupa angka';
                  }

                  if (age < 17 || age > 100) {
                    return 'Usia harus antara 17 dan 100';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Tombol simpan.
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const Key('edit_save'),
                  onPressed: isLoading ? null : saveProfile,
                  icon: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(isLoading ? 'Menyimpan...' : 'Simpan Perubahan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
