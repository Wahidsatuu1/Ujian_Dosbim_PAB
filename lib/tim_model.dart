class Tim {
  // Deklarasi variabel sesuai dengan kolom pada tabel di soal
  // id_tim menggunakan String karena di Firebase ID dokumen berupa String,
  // tapi kita bisa menyimpannya sebagai field tambahan jika dibutuhkan.
  // Untuk keperluan CRUD dasar, kita gunakan id dari document Firebase.
  String id;
  String namaTim;
  String grup;
  int poin;
  String pelatih;

  // Constructor untuk menginisialisasi objek Tim
  Tim({
    required this.id,
    required this.namaTim,
    required this.grup,
    required this.poin,
    required this.pelatih,
  });

  // Fungsi ini digunakan untuk mengubah format data dari Firebase (Map/JSON) menjadi objek Tim
  // Sangat berguna saat kita melakukan Read data dari Firebase
  factory Tim.fromMap(Map<String, dynamic> data, String documentId) {
    return Tim(
      id: documentId, // Menyimpan ID dokumen dari Firebase
      namaTim: data['nama_tim'] ??
          '', // Mengambil data nama_tim, jika kosong diisi string kosong
      grup: data['grup'] ?? '',
      poin: data['poin']?.toInt() ??
          0, // Mengambil data poin dan memastikan tipe datanya integer
      pelatih: data['pelatih'] ?? '',
    );
  }

  // Fungsi ini digunakan untuk mengubah objek Tim menjadi format Map/JSON
  // Sangat berguna saat kita melakukan Create atau Update data ke Firebase
  Map<String, dynamic> toMap() {
    return {
      'nama_tim': namaTim,
      'grup': grup,
      'poin': poin,
      'pelatih': pelatih,
      // id tidak perlu dimasukkan ke field dokumen karena sudah menjadi ID Dokumen di Firebase
    };
  }
}
