import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/models/book.dart';

class BukuService {
  final supabase = Supabase.instance.client;

  Future<List<Book>> getBuku() async {
    final data = await supabase.from('books').select();
    return data.map<Book>((e) => Book.fromJson(e)).toList();
  }

  Future<void> tambahBuku(Book book) async {
    await supabase.from('books').insert(book.toMap());
  }

  Future<void> editBuku(int id, Book book) async {
    await supabase.from('books').update(book.toMap()).eq('id', id);
  }

  Future<void> hapusBuku(int id) async {
    await supabase.from('books').delete().eq('id', id);
  }
}
