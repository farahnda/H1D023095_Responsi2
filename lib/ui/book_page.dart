import 'package:flutter/material.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/models/book.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/ui/login_page.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/ui/book_detail.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/ui/book_form.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookPage extends StatefulWidget {
  const BookPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _BookPageState createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  final supabase = Supabase.instance.client;
  late Future<List<Book>> futureBooks;

  @override
  void initState() {
    super.initState();
    futureBooks = getBooks();
  }

  // Ambil data dari Supabase
  Future<List<Book>> getBooks() async {
    final response = await supabase.from('book').select();
    return (response as List).map((e) => Book.fromJson(e)).toList();
  }

  // Refresh daftar buku
  void refresh() {
    setState(() {
      futureBooks = getBooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventaris Buku Farah'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: GestureDetector(
              child: const Icon(Icons.add, size: 26.0),
              onTap: () async {
                // Buka BookForm untuk tambah buku
                final bool? isAdded = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BookForm()),
                );

                if (isAdded == true) {
                  refresh(); // refresh daftar jika ada perubahan
                }
              },
            ),
          )
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            ListTile(
              title: const Text('Logout'),
              trailing: const Icon(Icons.logout),
              onTap: () async {
                await Supabase.instance.client.auth.signOut();
                // ignore: use_build_context_synchronously
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => LoginPage()),
                  (route) => false,
                );
              },
            )
          ],
        ),
      ),
      body: FutureBuilder<List<Book>>(
        future: futureBooks,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text("Gagal memuat data: ${snapshot.error}"),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada data buku"));
          }

          return ListBook(
            list: snapshot.data!,
            refresh: refresh,
          );
        },
      ),
    );
  }
}

class ListBook extends StatelessWidget {
  final List<Book> list;
  final VoidCallback refresh;

  const ListBook({super.key, required this.list, required this.refresh});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, i) {
        return ItemBook(
          book: list[i],
          refresh: refresh,
        );
      },
    );
  }
}

class ItemBook extends StatelessWidget {
  final Book book;
  final VoidCallback refresh;

  const ItemBook({super.key, required this.book, required this.refresh});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        // Buka BookDetail, tunggu hasil edit/hapus
        final bool? isChanged = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => BookDetail(book: book)),
        );

        if (isChanged == true) {
          refresh(); // refresh daftar buku jika ada perubahan
        }
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: ListTile(
          title: Text(
            book.judul,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Harga: Rp ${book.harga}"),
              Text("Penulis: ${book.penulis}"),
              Text("Penerbit: ${book.penerbit}"),
            ],
          ),
          trailing: Text(
            "Stok: ${book.jumlah}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
