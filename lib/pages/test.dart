
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:profil_mahasiswa/firebase_options.dart';

Future<void> main() async { 
  WidgetsFlutterBinding.ensureInitialized(); 
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: HomePage() 
  ));
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Center(
        child: Text('Hapus Catatan FireStore')
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final user = FirebaseAuth.instance.currentUser;
            if (user == null) return;

            final notesRef = FirebaseFirestore.instance.collection('notes');
            final snap = await notesRef
            .where ('uid', isEqualTo: user.uid)
            .limit(1)
            .get();
            
            if (snap.docs.isEmpty) return;

            final noteId = snap.docs.first.id;
            await notesRef.doc(noteId).delete();
            if (!context.mounted) return;
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('catatan dihapus!')),
            );
            
          },
          child: const Icon(Icons.delete),

        ),
      );
  }
}

//Hapus dokumen dengan ID notedId dari notesRef menggunakan .doc(noteId) .delete()
//tampilkan snackbar bertuliskan 'catatan dihapus!'