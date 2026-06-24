import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'tim_model.dart'; // Import struktur data Tim

class FormScreen extends StatefulWidget {
  final Tim? tim;

  const FormScreen({Key? key, this.tim}) : super(key: key);

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaTimController = TextEditingController();
  final _grupController = TextEditingController();
  final _poinController = TextEditingController();
  final _pelatihController = TextEditingController();
  final CollectionReference timCollection = FirebaseFirestore.instance.collection('piala_dunia');
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.tim != null) {
      _namaTimController.text = widget.tim!.namaTim;
      _grupController.text = widget.tim!.grup;
      _poinController.text = widget.tim!.poin.toString();
      _pelatihController.text = widget.tim!.pelatih;
    }
  }

  Future<void> _simpanData() async {
    if (_formKey.currentState!.validate()) {
      setState(() { _isLoading = true; });

      try {
        if (widget.tim == null) {
          await timCollection.add({
            'nama_tim': _namaTimController.text,
            'grup': _grupController.text.toUpperCase(),
            'poin': int.parse(_poinController.text),
            'pelatih': _pelatihController.text,
          });
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data berhasil ditambahkan')));
        } else {
          await timCollection.doc(widget.tim!.id).update({
            'nama_tim': _namaTimController.text,
            'grup': _grupController.text.toUpperCase(),
            'poin': int.parse(_poinController.text),
            'pelatih': _pelatihController.text,
          });
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data berhasil diubah')));
        }
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
      } finally {
        setState(() { _isLoading = false; });
      }
    }
  }

  @override
  void dispose() {
    _namaTimController.dispose();
    _grupController.dispose();
    _poinController.dispose();
    _pelatihController.dispose();
    super.dispose();
  }

  // Membuat helper untuk Input Decoration yang modern
  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF0F172A)),
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF0F172A), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE3003F), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditMode = widget.tim != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isEditMode ? 'Ubah Data Tim' : 'Tambah Tim Baru', style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Image / Icon (Gambar Piala Asli)
              Image.network(
                'https://upload.wikimedia.org/wikipedia/commons/1/17/FIFA_World_Cup_trophy.png',
                height: 140,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback jika tidak ada internet atau gambar gagal dimuat
                  return const Icon(Icons.emoji_events_rounded, size: 90, color: Color(0xFFFFD700));
                },
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _namaTimController,
                decoration: _buildInputDecoration('Nama Tim (Negara)', Icons.flag_rounded),
                validator: (value) => (value == null || value.isEmpty) ? 'Nama Tim harus diisi' : null,
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _grupController,
                decoration: _buildInputDecoration('Grup (A-H)', Icons.group_rounded),
                maxLength: 1,
                textCapitalization: TextCapitalization.characters,
                validator: (value) => (value == null || value.isEmpty) ? 'Grup harus diisi' : null,
              ),
              const SizedBox(height: 4),

              TextFormField(
                controller: _poinController,
                decoration: _buildInputDecoration('Jumlah Poin', Icons.score_rounded),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Jumlah Poin harus diisi';
                  if (int.tryParse(value) == null) return 'Poin harus berupa angka';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _pelatihController,
                decoration: _buildInputDecoration('Nama Pelatih', Icons.person_rounded),
                validator: (value) => (value == null || value.isEmpty) ? 'Nama Pelatih harus diisi' : null,
              ),
              const SizedBox(height: 40),

              ElevatedButton(
                onPressed: _isLoading ? null : _simpanData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE3003F), // Accent Red
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                ),
                child: _isLoading 
                  ? const SizedBox(
                      height: 24, width: 24, 
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)
                    )
                  : Text(
                      isEditMode ? 'Simpan Perubahan' : 'Simpan Data Tim',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
