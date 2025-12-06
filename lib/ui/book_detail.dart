import 'package:flutter/material.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/ui/book_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/models/book.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/ui/book_form.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/widget/success_dialog.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/widget/warning_dialog.dart';

class BookDetail extends StatefulWidget {
  final Book book; // buat final supaya lebih aman
  const BookDetail({super.key, required this.book});
  
  @override
  // ignore: library_private_types_in_public_api
  _BookDetailState createState() => _BookDetailState();
}

class _BookDetailState extends State<BookDetail> {
  final supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Inventaris Buku Farah')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            info("Judul", book.judul),
            info("Harga", "Rp ${book.harga}"),
            info("Jumlah", "${book.jumlah}"),
            info("Tanggal Masuk", book.tanggalMasuk),
            info("Volume", "${book.volume}"),
            info("Penulis", book.penulis),
            info("Penerbit", book.penerbit),
            const SizedBox(height: 20),
            _tombolHapusEdit(),
          ],
        ),
      ),
    );
  }

  Widget info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label : ", style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _tombolHapusEdit() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Tombol Edit
        OutlinedButton(
          child: const Text("EDIT"),
          onPressed: () async {
            Navigator.push( 
              context,
              MaterialPageRoute(builder: (_) => BookForm(book: widget.book)),
            );
          },
        ),
        // Tombol Hapus
        OutlinedButton(
          child: const Text("DELETE"),
          onPressed: () => confirmHapus(),
        ),
      ],
    );
  }

  void confirmHapus() {
    AlertDialog alertDialog = AlertDialog(
      content: const Text("Yakin ingin menghapus data ini?"),
      actions: [
        // Tombol Hapus
        OutlinedButton(
          child: const Text("Ya"),
          onPressed: () async {
            Navigator.pop(context);
            try {
              await supabase.from('book').delete().eq('id', widget.book.id!);
              
              // Tampilkan dialog sukses
              await showDialog(
                // ignore: use_build_context_synchronously
                context: context,
                barrierDismissible: false,
                builder: (successDialogContext) => SuccessDialog(
                  description: "Buku berhasil dihapus",
                  okClick: () {
                    Navigator.pop(context, true);
                  },
                ),
              );
            } catch (e) {
              showDialog(
                // ignore: use_build_context_synchronously
                context: context,
                builder: (_) => const WarningDialog(description: "Hapus gagal, silahkan coba lagi"),
              );
            }
          },
        ),
        OutlinedButton(
          child: const Text("Batal"),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
    showDialog(builder: (context) => alertDialog, context: context);
  }
}
