import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'tim_model.dart'; // Import struktur data Tim
import 'form_screen.dart'; // Import halaman form untuk Tambah dan Ubah data

// Class bantuan untuk mengatur warna tema kartu berdasarkan negara
class TeamTheme {
  final Color background;
  final Color titleText;
  final Color subText;
  final Color editIcon;
  final Color deleteIcon;

  TeamTheme(this.background, this.titleText, this.subText, this.editIcon, this.deleteIcon);
}

// Fungsi untuk menentukan warna berdasarkan nama negara (Warna Bendera/Jersey)
TeamTheme _getTeamTheme(String countryName) {
  final name = countryName.toLowerCase();
  
  if (name.contains('argentina')) {
    return TeamTheme(const Color(0xFF43A1D5), Colors.white, Colors.white70, Colors.white, Colors.white);
  } else if (name.contains('prancis') || name.contains('france')) {
    return TeamTheme(const Color(0xFF002395), Colors.white, Colors.white70, Colors.white, Colors.white);
  } else if (name.contains('brasil') || name.contains('brazil')) {
    // Brazil: Kuning background, tulisan hijau, tombol merah
    return TeamTheme(const Color(0xFFFFDF00), const Color(0xFF009739), const Color(0xFF009739).withOpacity(0.8), const Color(0xFF009739), const Color(0xFFE3003F));
  } else if (name.contains('jerman') || name.contains('germany')) {
    // Jerman: Hitam background, ikon kuning/merah
    return TeamTheme(const Color(0xFF111111), Colors.white, Colors.white70, const Color(0xFFFFCE00), const Color(0xFFDD0000));
  } else if (name.contains('spanyol') || name.contains('spain')) {
    return TeamTheme(const Color(0xFFAD1519), Colors.white, Colors.white70, const Color(0xFFFABD00), Colors.white);
  } else if (name.contains('inggris') || name.contains('england')) {
    return TeamTheme(Colors.white, const Color(0xFFCE1124), Colors.grey.shade700, const Color(0xFF00247D), const Color(0xFFCE1124));
  } else if (name.contains('portugal')) {
    return TeamTheme(const Color(0xFFFF0000), Colors.white, Colors.white70, const Color(0xFF006600), Colors.white);
  } else if (name.contains('belanda') || name.contains('netherlands')) {
    return TeamTheme(const Color(0xFFF36C21), Colors.white, Colors.white70, Colors.white, Colors.white);
  } else if (name.contains('italia') || name.contains('italy')) {
    return TeamTheme(const Color(0xFF0066B2), Colors.white, Colors.white70, Colors.white, Colors.white);
  } else if (name.contains('indonesia')) {
    return TeamTheme(const Color(0xFFED1C24), Colors.white, Colors.white70, Colors.white, Colors.white);
  } else if (name.contains('jepang') || name.contains('japan')) {
    return TeamTheme(const Color(0xFF000555), Colors.white, Colors.white70, Colors.white, const Color(0xFFBC002D));
  } else if (name.contains('korea')) {
    return TeamTheme(const Color(0xFFC60C30), Colors.white, Colors.white70, Colors.white, const Color(0xFF003478));
  }
  
  // Default (White Card)
  return TeamTheme(Colors.white, const Color(0xFF0F172A), Colors.grey.shade600, const Color(0xFF006847), const Color(0xFFE3003F));
}

// Halaman Utama untuk menampilkan daftar tim (Read)
class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Koleksi referensi ke tabel 'piala_dunia' di Firebase Firestore
    final CollectionReference timCollection = FirebaseFirestore.instance.collection('piala_dunia');

    return Scaffold(
      backgroundColor: Colors.grey[100], // Latar belakang yang lebih modern
      appBar: AppBar(
        title: const Text('World Cup 2026 Teams', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: timCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFE3003F)));
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Terjadi kesalahan saat memuat data'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sports_soccer, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text('Belum ada data tim.', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                ],
              )
            );
          }

          final List<DocumentSnapshot> documents = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final document = documents[index];
              final data = document.data() as Map<String, dynamic>;
              final tim = Tim.fromMap(data, document.id);

              // Ambil tema warna berdasarkan nama tim
              final theme = _getTeamTheme(tim.namaTim);

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: theme.background,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: theme.background == Colors.white 
                          ? Colors.black.withOpacity(0.04) 
                          : theme.background.withOpacity(0.4), // Bayangan mengikuti warna kartu
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: CircleAvatar(
                    radius: 25,
                    backgroundColor: theme.titleText == Colors.white ? Colors.white : const Color(0xFF0F172A),
                    child: Text(
                      tim.namaTim.isNotEmpty ? tim.namaTim[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        color: theme.titleText == Colors.white ? theme.background : Colors.white, 
                        fontSize: 20
                      ),
                    ),
                  ),
                  title: Text(
                    tim.namaTim,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: theme.titleText),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Grup: ${tim.grup} • Poin: ${tim.poin}\nPelatih: ${tim.pelatih}',
                      style: TextStyle(color: theme.subText, height: 1.4),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit_rounded, color: theme.editIcon),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FormScreen(tim: tim),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_rounded, color: theme.deleteIcon),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              title: const Text('Hapus Data'),
                              content: Text('Apakah Anda yakin ingin menghapus tim ${tim.namaTim}?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                                ),
                                TextButton(
                                  onPressed: () {
                                    timCollection.doc(tim.id).delete();
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('${tim.namaTim} berhasil dihapus')),
                                    );
                                  },
                                  child: const Text('Hapus', style: TextStyle(color: Color(0xFFE3003F), fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const FormScreen(),
            ),
          );
        },
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Tim', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
