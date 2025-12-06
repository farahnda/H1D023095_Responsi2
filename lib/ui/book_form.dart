import 'package:flutter/material.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/models/book.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/ui/book_page.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/widget/success_dialog.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/widget/warning_dialog.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ignore: must_be_immutable
class BookForm extends StatefulWidget {
  final Book? book;
  // ignore: prefer_const_constructors_in_immutables
  BookForm({super.key, this.book});

  @override
  // ignore: library_private_types_in_public_api
  _BookFormState createState() => _BookFormState();
}

class _BookFormState extends State<BookForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String judul = "Tambah Inventaris Farah";
  String tombolSubmit = "SIMPAN";

  final _judulController = TextEditingController();
  final _hargaController = TextEditingController();
  final _jumlahController = TextEditingController();
  final _tanggalController = TextEditingController();
  final _volumeController = TextEditingController();
  final _penulisController = TextEditingController();
  final _penerbitController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initForm();
  }

  void _initForm() {
    if (widget.book != null) {
      judul = "Ubah Inventaris Farah";
      tombolSubmit = "UBAH";
      _judulController.text = widget.book!.judul;
      _hargaController.text = widget.book!.harga.toString();
      _jumlahController.text = widget.book!.jumlah.toString();
      _tanggalController.text = widget.book!.tanggalMasuk;
      _volumeController.text = widget.book!.volume.toString();
      _penulisController.text = widget.book!.penulis;
      _penerbitController.text = widget.book!.penerbit;
    } else {
      judul = "Tambah Inventaris Farah";
      tombolSubmit = "SIMPAN";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("$judul Farah")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                inputText("Judul Buku", _judulController),
                inputNumber("Harga", _hargaController),
                inputNumber("Jumlah", _jumlahController),
                inputText("Tanggal Masuk (YYYY-MM-DD)", _tanggalController),
                inputNumber("Volume", _volumeController),
                inputText("Penulis", _penulisController),
                inputText("Penerbit", _penerbitController),
                const SizedBox(height: 16),
                _buttonSubmit(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget inputText(String label, TextEditingController controller) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      controller: controller,
      validator: (value) => value!.isEmpty ? "$label harus diisi" : null,
    );
  }

  Widget inputNumber(String label, TextEditingController controller) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      controller: controller,
      validator: (value) => value!.isEmpty ? "$label harus diisi" : null,
    );
  }

  Widget _buttonSubmit() {
    return OutlinedButton(
      child: Text(tombolSubmit),
      onPressed: () {
        if (_formKey.currentState!.validate() && !_isLoading) {
          if (widget.book != null) {
            _updateBook();
          } else {
            _addBook();
          }
        }
      },
    );
  }

  void _addBook() async {
    setState(() => _isLoading = true);
    try {
      await Supabase.instance.client.from('book').insert({
        'judul': _judulController.text,
        'harga': int.parse(_hargaController.text),
        'jumlah': int.parse(_jumlahController.text),
        'tanggalMasuk': _tanggalController.text,
        'volume': int.parse(_volumeController.text),
        'penulis': _penulisController.text,
        'penerbit': _penerbitController.text,
      });

      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (_) => SuccessDialog(
          description: "Buku berhasil ditambahkan",
          okClick: () {
            Navigator.pop(context); // tutup dialog
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const BookPage()),
              (route) => false,
            );
          },
        ),
      );
    } on PostgrestException catch (error) {
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (_) => WarningDialog(
          description: "Simpan gagal (DB Error): ${error.message}",
        ),
      );
    } catch (e) {
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (_) => WarningDialog(
          description: "Simpan gagal (Umum): $e",
        ),
      );
    }
    setState(() => _isLoading = false);
  }

  void _updateBook() async {
    setState(() => _isLoading = true);
    try {
      await Supabase.instance.client
          .from('book')
          .update({
            'judul': _judulController.text,
            'harga': int.parse(_hargaController.text),
            'jumlah': int.parse(_jumlahController.text),
            'tanggalMasuk': _tanggalController.text,
            'volume': int.parse(_volumeController.text),
            'penulis': _penulisController.text,
            'penerbit': _penerbitController.text,
          })
          .eq('id', widget.book!.id!);

      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        barrierDismissible: false,
        builder: (_) => SuccessDialog(
          description: "Buku berhasil diperbarui",
          okClick: () {
            Navigator.pop(context); // tutup dialog
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const BookPage()),
              (route) => false,
            );
          },
        ),
      );
    } on PostgrestException catch (error) {
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (_) => WarningDialog(
          description: "Update gagal (DB Error): ${error.message}",
        ),
      );
    } catch (e) {
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (_) => WarningDialog(
          description: "Update gagal (Umum): $e",
        ),
      );
    }
    setState(() => _isLoading = false);
  }
}
