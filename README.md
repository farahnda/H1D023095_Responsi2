# Responsi 2 Mobile Paket 3 - Inventaris Farah

Nama: Farah Tsani Maulida

NIM: H1D023095

Shift D -> Shift F

## Video Demo Aplikasi
https://github.com/user-attachments/assets/fefd0c7b-28e8-4308-9bd1-4a90222ab5df

## Spesifikasi API
API yang digunakan: **Supabase**.
### Properti
| Properti       | Tipe               | Keterangan                                               |
|----------------|--------------------|----------------------------------------------------------|
| `supabase`     | `SupabaseClient`   | Instance Supabase yang digunakan untuk akses API         |

1. Autentikasi
   - Endpoint / Fungsi: SupabaseAuth.signUp() dan SupabaseAuth.signIn()
   - Deskripsi: Digunakan untuk registrasi dan login user.
   - Parameter:
     - email (String) – email user
     - password (String) – password user
   - Response: Objek user dengan id, email, session (token akses)
2. CRUD Data
   - Endpoint / Fungsi: supabase.from('nama_tabel').select() / insert() / update() / delete()
   - Deskripsi: Mengambil, menambahkan, mengubah, atau menghapus data dari tabel tertentu di Supabase.
   - Contoh Query:
     ` final response = await supabase.from('books').select().eq('id', 1); `
   - Response: Array/objek data sesuai query

## Penjelasan Kode

### Model
#### ` lib\models\book.dart `
Class `Book` digunakan untuk merepresentasikan data buku dalam aplikasi inventaris. Berikut penjelasan tiap bagian:

##### 1. Properti / Field
| Properti       | Tipe      | Keterangan                                 |
|----------------|----------|-------------------------------------------|
| id             | int?     | ID buku (opsional, dari database)         |
| judul          | String   | Judul buku                                 |
| harga          | int      | Harga buku                                 |
| jumlah         | int      | Jumlah buku tersedia                        |
| tanggalMasuk   | String   | Tanggal buku masuk ke inventaris           |
| volume         | int      | Volume / edisi buku                        |
| penulis        | String   | Nama penulis                               |
| penerbit       | String   | Nama penerbit                              |

##### 2. Konstruktor (Book)
```dart
Book({
  this.id,
  required this.judul,
  required this.harga,
  required this.jumlah,
  required this.tanggalMasuk,
  required this.volume,
  required this.penulis,
  required this.penerbit,
});
```
- Fungsi: Membuat objek Book baru.
- Detail:
  - id bersifat opsional (int?) karena biasanya di-generate otomatis oleh database.
  - Properti lain wajib diisi (required) agar objek Book selalu lengkap.

##### 3. Factory Constructor ` fromJson`
```dart
factory Book.fromJson(Map<String, dynamic> json) => Book(
  id: json['id'],
  judul: json['judul'],
  harga: json['harga'],
  jumlah: json['jumlah'],
  tanggalMasuk: json['tanggalMasuk'],
  volume: json['volume'],
  penulis: json['penulis'],
  penerbit: json['penerbit'],
);
```
- Fungsi: Mengubah data JSON (dari Supabase / API) menjadi objek Book.
- Bagian penting:
  - json['id'] → mengambil nilai `id` dari database.
  - Semua properti lain juga dipetakan dari JSON ke field objek.
- Alur kerja:
  - Supabase mengembalikan data sebagai Map<String, dynamic>
  - `fromJson` membuat objek `Book` dari Map
  - Hasilnya bisa langsung dipakai di kode, misal untuk UI
- Contoh pemakaian:
  ` var book = Book.fromJson(responseData); `

##### 4. Method `toMap()`
```dart
Map<String, dynamic> toMap() => {
  'judul': judul,
  'harga': harga,
  'jumlah': jumlah,
  'tanggalMasuk': tanggalMasuk,
  'volume': volume,
  'penulis': penulis,
  'penerbit': penerbit,
};
```
  - Fungsi: Mengubah objek `Book` menjadi `Map<String, dynamic>` agar bisa dikirim ke database / Supabase.
  - Bagian penting:
    - Semua field yang dikirim ke database dipetakan menjadi key-value.
    - id tidak dikirim karena biasanya database otomatis generate.
- Alur kerja:
  - Objek Book sudah dibuat / diedit
  - toMap() dipanggil untuk menghasilkan Map<String, dynamic>
  - Map ini dipakai di insert() atau update() Supabase
- Contoh pemakaian:
  ` await supabase.from('books').insert([book.toMap()]);`

### Services

#### `lib\services\auth_service.dart`
Class `AuthService` digunakan untuk mengelola autentikasi user melalui Supabase. Berikut detail fungsinya:

##### 1. Properti
` final supabase = Supabase.instance.client; `
- Fungsi: Instance Supabase untuk mengakses tabel dan API database.

##### 2. Method `register(email, password)`
```dart
Future<void> register(email, password) async {
  await supabase.auth.signUp(email: email, password: password);
}
```
- Fungsi: Mendaftarkan user baru ke Supabase.
- Parameter:
  - email (String) – email user
  - password (String) – password user
- Response: Tidak mengembalikan data, tapi Supabase akan membuat akun baru.

##### 3. Method `login(email, password)`
```dart
Future<void> login(email, password) async {
  await supabase.auth.signInWithPassword(email: email, password: password);
}
```
- Fungsi: Login user yang sudah terdaftar.
- Parameter:
  - email (String) – email user
  - password (String) – password user
- Response: Session login disimpan oleh Supabase client.

##### 4. Method `logout()`
```dart
Future<void> logout() async {
  await supabase.auth.signOut();
}
```
- Fungsi: Logout user yang sedang login.
- Response: Menghapus session Supabase.
- Contoh penggunaan:
  ` await AuthService().logout(); `

#### `lib\services\book_service.dart`
Class `BukuService` digunakan untuk mengelola data buku melalui Supabase, meliputi operasi CRUD (Create, Read, Update, Delete).

##### 1. Properti
` final supabase = Supabase.instance.client; `
- Fungsi: Instance Supabase untuk mengakses tabel dan API database.

##### 2. Method `getBuku()`
```dart
Future<List<Book>> getBuku() async {
  final data = await supabase.from('books').select();
  return data.map<Book>((e) => Book.fromJson(e)).toList();
}
```
- Fungsi: Mengambil semua data buku dari tabel `book`.
- Alur kerja:
  - Memanggil Supabase select() untuk mengambil data dari tabel books.
  - Data yang diterima berbentuk List<Map<String, dynamic>>.
  - Menggunakan map dan Book.fromJson() untuk mengubah setiap item menjadi objek Book.
  - Mengembalikan List<Book> siap pakai di UI atau logika lain.

##### 3. Method `tambahBuku(Book book)`
```dart
Future<void> tambahBuku(Book book) async {
  await supabase.from('books').insert(book.toMap());
}
```
- Fungsi: Menambahkan buku baru ke tabel `book`.
- Alur kerja:
  - Memanggil book.toMap() untuk mengubah objek menjadi Map<String, dynamic>.
  - Memasukkan data ke Supabase menggunakan insert().

##### 4. Method `hapusBuku(int id)`
```dart
Future<void> hapusBuku(int id) async {
  await supabase.from('books').delete().eq('id', id);
}
```
- Fungsi: Mengubah data buku berdasarkan id.
- Alur kerja:
  - Objek Book diubah menjadi Map dengan toMap().
  - Memanggil update() Supabase untuk mengubah data.
  - `eq('id', id)` memastikan hanya data dengan ID tertentu yang diubah.

##### 5. Method `editBuku(int id, Book book)`
```dart
Future<void> editBuku(int id, Book book) async {
  await supabase.from('books').update(book.toMap()).eq('id', id);
}
```
- Fungsi: Menghapus buku dari tabel books berdasarkan id.
- Alur kerja:
  - Memanggil delete() Supabase.
  - `eq('id', id)` memastikan hanya buku dengan ID tertentu yang dihapus.
 
### UI
#### `lib\ui\book_detail.dart`
Class `BookDetail` menampilkan detail informasi buku dan menyediakan tombol untuk edit dan hapus data.

##### 1. Properti
```dart
final Book book;
final supabase = Supabase.instance.client;
```
Penjelasan: 
- book → Objek Book yang detailnya akan ditampilkan.
- supabase → Instance Supabase untuk akses database.

##### 2. Method `build(BuildContext context)`
```dart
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
```
- Fungsi: Membangun tampilan UI halaman detail buku.
- Detail:
  - Menggunakan Scaffold dengan AppBar.
  - Column menampilkan info tiap field buku menggunakan method info().
  - Di bagian bawah, menampilkan tombol EDIT dan DELETE menggunakan _tombolHapusEdit().
    
##### 3. Method `info(String label, String value)`
```dart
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
```
- Fungsi: Membuat baris informasi dengan label dan value.
- Alur kerja:
  - Label dicetak tebal.
  - Value ditampilkan di samping label dengan Expanded agar rapi.
    
##### 4. Method `_tombolHapusEdit()`
```dart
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
```
- Fungsi: Menampilkan tombol EDIT dan DELETE.
- Alur kerja:
  - Tombol EDIT → Navigasi ke halaman BookForm dengan objek Book saat ini.
  - Tombol DELETE → Memanggil method confirmHapus() untuk menampilkan konfirmasi penghapusan.

##### 5. Method confirmHapus()
```dart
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
```
- Fungsi: Menampilkan dialog konfirmasi sebelum menghapus buku.
- Alur kerja:
  - Membuka AlertDialog dengan opsi Ya dan Batal.
  - Jika Ya:
    - Memanggil Supabase delete() berdasarkan id.
    - Menampilkan SuccessDialog jika berhasil.
    - Menampilkan WarningDialog jika gagal.
  - Jika Batal → Dialog ditutup tanpa aksi.
- Catatan:
- widget.book.id! digunakan karena id wajib ada saat hapus.
- Contoh pemakaian:
  - User menekan tombol DELETE, dialog muncul → user konfirmasi → buku dihapus dari Supabase

#### `lib\ui\book_form.dart`
Class BookForm digunakan untuk menambah atau mengubah data buku melalui Supabase.

##### 1. Properti & Controller
```dart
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
```
- _formKey → Digunakan untuk validasi form.
- _isLoading → Menandakan proses simpan/update sedang berjalan.
- judul & tombolSubmit → Menentukan judul halaman dan label tombol sesuai mode (Tambah / Ubah).
- Controller → Menyimpan input user untuk masing-masing field buku.

##### 2. Method _initForm()
```dart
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
```
- Fungsi: Mengatur mode form berdasarkan widget.book.
- Alur kerja:
  - Jika widget.book ada → mode Ubah, prefill controller dengan data buku.
  - Jika null → mode Tambah, semua field kosong.
    
##### 3. Method build(BuildContext context)
```dart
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
```
- Fungsi: Membangun UI form.
- Detail:
  - AppBar menampilkan judul sesuai mode.
  - Form dengan TextFormField untuk setiap field buku.
  - _buttonSubmit() di bagian bawah untuk simpan/ubah data.
    
##### 4. Method inputText(String label, TextEditingController controller)
```dart
Widget inputText(String label, TextEditingController controller) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      controller: controller,
      validator: (value) => value!.isEmpty ? "$label harus diisi" : null,
    );
  }
```
- Fungsi: Membuat field input teks dengan validasi kosong.
  
##### 5. Method inputNumber(String label, TextEditingController controller)
```dart
Widget inputNumber(String label, TextEditingController controller) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      controller: controller,
      validator: (value) => value!.isEmpty ? "$label harus diisi" : null,
    );
  }
```
- Fungsi: Membuat field input angka dengan validasi kosong.

##### 6. Method _buttonSubmit()
```dart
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
```
- Fungsi: Tombol untuk submit form.
- Alur kerja:
  - Validasi form.
  - Jika mode Ubah → panggil _updateBook().
  - Jika mode Tambah → panggil _addBook().

##### 7. Method _addBook()
```dart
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
```
- Fungsi: Menambahkan buku baru ke Supabase.
- Alur kerja:
  - Set _isLoading = true.
  - Panggil insert() Supabase dengan data dari controller.
  - Tampilkan SuccessDialog jika berhasil → kembali ke halaman BookPage.
  - Tampilkan WarningDialog jika gagal.
  - Set _isLoading = false.

##### 8. Method _updateBook()
```dart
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
```
- Fungsi: Memperbarui data buku yang sudah ada.
- Alur kerja:
  - Set _isLoading = true.
  - Panggil update() Supabase dengan data dari controller berdasarkan widget.book.id.
  - Tampilkan SuccessDialog jika berhasil → kembali ke halaman BookPage.
  - Tampilkan WarningDialog jika gagal.
  - Set _isLoading = false.

#### `lib\ui\book_page.dart`
Class BookPage digunakan untuk menampilkan daftar buku, menambahkan buku baru, serta mengakses detail buku.

##### 1. Properti
```dart
final supabase = Supabase.instance.client;
late Future<List<Book>> futureBooks;
```
- supabase → Instance Supabase untuk akses database.
- futureBooks → Menyimpan hasil Future dari pengambilan daftar buku.

##### 2. Method _initForm()
```dart
@override
void initState() { super.initState(); futureBooks = getBooks(); }

Future<List<Book>> getBooks() async {
    final response = await supabase.from('book').select();
    return (response as List).map((e) => Book.fromJson(e)).toList();
  }
```
- Fungsi getBooks() → Mengambil daftar buku dari Supabase (select()), lalu mengubah setiap item menjadi objek Book.
- Alur kerja:
  - Panggil Supabase from('book').select().
  - Ubah List<Map<String, dynamic>> menjadi List<Book> dengan Book.fromJson().
  - Simpan di futureBooks untuk ditampilkan di FutureBuilder.
    
##### 3. Method refresh()
```dart
void refresh() {
    setState(() {
      futureBooks = getBooks();
    });
  }
```
- Fungsi: Refresh daftar buku setelah ada perubahan (tambah, edit, hapus).
    
##### 4. Method build(BuildContext context)
```dart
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
```
- Fungsi: Membangun tampilan UI halaman utama daftar buku.
- Detail:
  - AppBar → Menampilkan judul dan tombol tambah (+) untuk membuka BookForm.
  - Drawer → Menyediakan tombol Logout.
  - FutureBuilder → Menampilkan daftar buku, menampilkan loading, error, atau teks kosong sesuai kondisi.
  - Daftar buku ditampilkan melalui widget ListBook.  

##### Widget Pendukung

##### 5. ListBook
```dart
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
```
- Fungsi: Menampilkan daftar buku menggunakan ListView.builder.
- Parameter:
  - list → Daftar objek Book.
  - refresh → Fungsi untuk refresh daftar jika ada perubahan.
- Alur kerja:
  - Masing-masing item daftar dibuat menggunakan ItemBook.

##### 6. ItemBook
```dart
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
```
- Fungsi: Menampilkan satu item buku sebagai kartu (Card).
- Alur kerja:
  - Menampilkan judul, harga, penulis, penerbit, dan stok buku.
  - GestureDetector → Jika ditekan, buka halaman BookDetail.
  - Jika data diubah/hapus di BookDetail, panggil refresh() untuk memperbarui daftar.

##### 7. Tombol Tambah & Logout
- Tambah Buku (+) → Navigasi ke BookForm untuk menambahkan buku baru.
- Logout → Memanggil Supabase auth.signOut() dan kembali ke LoginPage.

#### `lib\ui\login_page.dart`
Class LoginPage digunakan untuk login user menggunakan Supabase.

##### 1. Properti & Controller
```dart
final _formKey = GlobalKey<FormState>();
bool _isLoading = false;

final _emailController = TextEditingController();
final _passwordController = TextEditingController();
```
- _formKey → Untuk validasi form login.
- _isLoading → Menandakan proses login sedang berjalan, digunakan untuk menonaktifkan tombol.
- _emailController & _passwordController → Menyimpan input user dari field email dan password.
##### 2. Method build(BuildContext context)
```dart
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _inputField(
                    "Email",
                    _emailController,
                    keyboard: TextInputType.emailAddress,
                    validator: (value) =>
                        value!.isEmpty ? "Email harus diisi" : null,
                  ),

                  const SizedBox(height: 16),

                  _inputField(
                    "Password",
                    _passwordController,
                    obscure: true,
                    validator: (value) =>
                        value!.isEmpty ? "Password harus diisi" : null,
                  ),

                  const SizedBox(height: 24),

                  _buttonLogin(),

                  const SizedBox(height: 20),

                  _menuRegistrasi(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
```
- Fungsi: Membangun tampilan UI halaman login.
- Detail:
  - AppBar menampilkan judul "Login".
  - Form di dalam Card dengan padding rapi.
  - Input email & password dibuat menggunakan _inputField().
  - Tombol Login (_buttonLogin()) di bagian bawah.
  - Menu untuk navigasi ke halaman registrasi (_menuRegistrasi()).
    
##### 3. Method _inputField()
```dart
Widget _inputField(
    String label,
    TextEditingController controller, {
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }
```
- Fungsi: Widget reusable untuk input text atau password.
- Alur kerja:
  - Menentukan label, controller, tipe keyboard, obscure text (untuk password), dan validator.
  - Validator sederhana untuk memastikan field tidak kosong.
    
##### 4. Method _buttonLogin()
```dart
Widget _buttonLogin() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading
            ? null
            : () {
                if (_formKey.currentState!.validate()) {
                  _submit();
                }
              },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: _isLoading
            ? const CircularProgressIndicator()
            : const Text("Login"),
      ),
    );
  }
```
- Fungsi: Tombol untuk login.
- Alur kerja:
  - Tombol full-width (SizedBox(width: double.infinity)).
  - Nonaktifkan saat _isLoading = true.
  - Panggil _submit() jika form valid.
  - Menampilkan CircularProgressIndicator saat login sedang diproses.

##### 5. Method _submit()
```dart
Future<void> _submit() async {
    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;

      final response = await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Debug response Supabase
      // ignore: avoid_print
      print("LOGIN RESPONSE: $response");

      if (response.user != null) {
        showDialog(
          // ignore: use_build_context_synchronously
          context: context,
          barrierDismissible: false,
          builder: (_) => SuccessDialog(
            description: "Login berhasil, selamat datang!",
            okClick: () {
              Navigator.pop(context);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const BookPage()),
                (route) => false,
              );
            },
          ),
        );
      } else if (response.session == null && response.user == null) {
        // Biasanya jika email verification aktif
        showDialog(
          // ignore: use_build_context_synchronously
          context: context,
          barrierDismissible: false,
          builder: (_) => const WarningDialog(
            description: "Login berhasil tapi perlu verifikasi email",
          ),
        );
      }
    } on AuthException catch (error) {
      // Tangkap error Supabase spesifik
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        barrierDismissible: false,
        builder: (_) => WarningDialog(
          description: "Login gagal: ${error.message}",
        ),
      );
    } catch (e) {
      // Tangkap error umum
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        barrierDismissible: false,
        builder: (_) => WarningDialog(
          description: "Login gagal: $e",
        ),
      );
    }

    setState(() => _isLoading = false);
  }
```
- Fungsi: Proses login user ke Supabase.
- Alur kerja:
  - Set _isLoading = true.
  - Panggil supabase.auth.signInWithPassword() dengan email & password dari controller.
  - Jika login berhasil:
    - Tampilkan SuccessDialog.
    - Navigasi ke BookPage.
  - Jika login gagal:
    - Tangkap AuthException atau error umum.
    - Tampilkan WarningDialog dengan pesan error.
  - Set _isLoading = false.

##### 6. Menu Registrasi
```dart
Widget _menuRegistrasi() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RegistrasiPage()),
        );
      },
      child: const Text(
        "Belum punya akun? Registrasi",
        style: TextStyle(color: Colors.blue),
      ),
    );
  }
}
```
- Fungsi: Menampilkan teks klik-able untuk navigasi ke halaman RegistrasiPage.
- Alur kerja:
  - User menekan teks → navigasi ke halaman registrasi.

#### `lib\ui\registrasi_page.dart`
RegistrasiPage digunakan untuk membuat akun baru di Supabase. Halaman ini berisi form registrasi dengan validasi lengkap.

##### 1. Properti & Controller
```dart
final _formKey = GlobalKey<FormState>();
bool _isLoading = false;

final _namaController = TextEditingController();
final _emailController = TextEditingController();
final _passwordController = TextEditingController();
final _konfirmasiController = TextEditingController();
```
- _formKey → Untuk validasi form.
- _isLoading → Menandakan proses registrasi sedang berjalan.
- Controller → Mengambil input user untuk nama, email, password, dan konfirmasi password.

##### 2. Method build(BuildContext context)
```dart
    Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Registrasi"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _inputField("Nama", _namaController, validator: (value) {
                    if (value!.length < 3) {
                      return "Nama minimal 3 karakter";
                    }
                    return null;
                  }),

                  const SizedBox(height: 16),

                  _inputField("Email", _emailController,
                      keyboard: TextInputType.emailAddress, validator: (value) {
                    if (value!.isEmpty) return "Email harus diisi";

                    final pattern =
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
                    if (!RegExp(pattern).hasMatch(value)) {
                      return "Email tidak valid";
                    }
                    return null;
                  }),

                  const SizedBox(height: 16),

                  _inputField("Password", _passwordController,
                      obscure: true, validator: (value) {
                    if (value!.length < 6) {
                      return "Password minimal 6 karakter";
                    }
                    return null;
                  }),

                  const SizedBox(height: 16),

                  _inputField("Konfirmasi Password", _konfirmasiController,
                      obscure: true, validator: (value) {
                    if (value != _passwordController.text) {
                      return "Konfirmasi password tidak sama";
                    }
                    return null;
                  }),

                  const SizedBox(height: 24),

                  _buttonRegistrasi(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
```
- Fungsi: Menyusun tampilan halaman registrasi.
- Isi utama:
  - AppBar menampilkan judul “Registrasi”.
  - Form berada dalam Card agar tampilan lebih rapi.
  - Empat input utama: nama, email, password, konfirmasi password.
  - Tombol registrasi (_buttonRegistrasi()).

##### 3. Method _inputField()
```dart
  Widget _inputField(String label, TextEditingController controller,
      {bool obscure = false,
      TextInputType keyboard = TextInputType.text,
      String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }
```
- Fungsi: Widget serbaguna untuk input teks.
- Detail:
  - Menerima parameter seperti label, controller, obscure text (untuk password), keyboard type, dan validator.
  - Digunakan ulang untuk semua field agar kode lebih bersih.
    
##### 4. Method _buttonRegistrasi()
```dart
Widget _buttonRegistrasi() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading
            ? null
            : () {
                if (_formKey.currentState!.validate()) {
                  _submit();
                }
              },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: _isLoading
            ? const CircularProgressIndicator()
            : const Text("Registrasi"),
      ),
    );
  }
```
- Fungsi: Menampilkan tombol registrasi.
- Alur:
  - Tombol dibuat full width.\
  - Disabled saat _isLoading = true.
  - Jika form valid → jalankan _submit().
  - Saat loading, mengganti teks tombol menjadi CircularProgressIndicator.

##### 5. Method _submit()
```dart
  Future<void> _submit() async {
    setState(() => _isLoading = true);

    final supabase = Supabase.instance.client;

    try {
      final response = await supabase.auth.signUp(
        email: _emailController.text,
        password: _passwordController.text,
        data: {"name": _namaController.text},
      );

      // ignore: avoid_print
      print("SIGNUP RESPONSE: $response");

      if (response.user != null) {
        showDialog(
          // ignore: use_build_context_synchronously
          context: context,
          barrierDismissible: false,
          builder: (_) => SuccessDialog(
            description: "Registrasi berhasil, silakan login",
            okClick: () => Navigator.pop(context),
          ),
        );
      }
    } on AuthException catch (error) {
      // Tangkap error Supabase spesifik
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        barrierDismissible: false,
        builder: (_) => WarningDialog(
          description: "Registrasi gagal: ${error.message}",
        ),
      );
    } catch (e) {
      // Tangkap error umum
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        barrierDismissible: false,
        builder: (_) => WarningDialog(
          description: "Registrasi gagal: $e",
        ),
      );
    }

    setState(() => _isLoading = false);
  }
```
- Fungsi: Menjalankan proses registrasi Supabase.
- Proses:
  - Set _isLoading = true.
  - Panggil supabase.auth.signUp() menggunakan email dan password.
  - Sertakan data "name" yang disimpan sebagai metadata Supabase.
- Jika registrasi berhasil:
  - Tampilkan SuccessDialog dengan pesan berhasil.
- Jika terjadi error:
  - Tangkap AuthException untuk error spesifik Supabase.
  - Tangkap error umum untuk kasus lainnya.
  - Tampilkan WarningDialog.
- Set _isLoading = false setelah proses selesai.

### lib\main.dart
File ini adalah entry point aplikasi Flutter dan bertanggung jawab untuk:
1. Menginisialisasi Supabase
2. Menentukan halaman awal (Login atau BookPage)
3. Menjalankan aplikasi Flutter dengan tema yang digunakan

#### 1. Inisialisasi Supabase
``` dart
await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
```
- Fungsi: Menghubungkan aplikasi ke project Supabase.
- Parameter:
  - supabaseUrl → URL project Supabase
  - supabaseKey → anon-key untuk akses klien
  - Wajib dipanggil sebelum runApp(), sehingga koneksi siap sebelum UI berjalan.

#### 2. Class MyApp (StatefulWidget)
```dart
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _MyAppState createState() => _MyAppState();
}
```
- Membungkus aplikasi dan menentukan halaman pertama yang akan ditampilkan.
- Dipilih sebagai Stateful karena perlu mengecek status login secara dinamis.

#### 3. State _MyAppState
Properti utama:
```dart
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget page = const CircularProgressIndicator();

  @override
  void initState() {
    super.initState();
    isLogin();
  }

  void isLogin() {
    final user = Supabase.instance.client.auth.currentUser;

    setState(() {
      if (user != null) {
        page = const BookPage();
      } else {
        page = const LoginPage();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Responsi 2 Mobile Paket 3 H1D023095',
      debugShowCheckedModeBanner: false,
      home: page,
      theme: ThemeData(
        primarySwatch: Colors.brown,
        appBarTheme: const AppBarTheme(backgroundColor: Colors.brown),
        floatingActionButtonTheme:
            const FloatingActionButtonThemeData(backgroundColor: Colors.brown),
      ),
    );
  }
}
```
- page berfungsi sebagai placeholder sebelum login dicek.
  
#### Method initState()
```dart
void initState() {
  super.initState();
  isLogin();
}
```
- Dipanggil pertama kali saat aplikasi dijalankan.
- Langsung memanggil isLogin() untuk menentukan halaman awal.
  
#### 5. Method isLogin()
```dart
void isLogin() {
  final user = Supabase.instance.client.auth.currentUser;

  setState(() {
    if (user != null) {
      page = const BookPage();
    } else {
      page = const LoginPage();
    }
  });
}
```
- Fungsi: Mengecek apakah user sedang login atau belum.
- currentUser → berisi data user jika sudah login.
- Jika user ada → tampilkan BookPage.
- Jika user belum login → tampilkan LoginPage.
- setState() digunakan agar UI berubah sesuai kondisi login.

#### 6. Method build()
```dart
return MaterialApp(
  title: 'Responsi 2 Mobile Paket 3 H1D023095',
  home: page,
  theme: ThemeData(
    primarySwatch: Colors.brown,
    appBarTheme: const AppBarTheme(backgroundColor: Colors.brown),
  ),
);
```
- Fungsi: Menyusun keseluruhan aplikasi Flutter.
- home: page → Menampilkan halaman yang sudah ditentukan dari isLogin().
- Tema diset menggunakan warna coklat untuk AppBar dan FloatingActionButton.
- debugShowCheckedModeBanner = false untuk menghilangkan banner debug.
