# Bossie AI Assistant - Engineering Task Breakdown

Dokumen ini berisi breakdown detail dari Product Requirements Document (PRD) menjadi tugas-tugas yang dapat langsung dieksekusi (actionable tasks). Task ini disusun secara berurutan agar mudah dipahami oleh junior engineer maupun AI coding agent.

## 🏗️ Phase 1: Database & Core Models
*Goal: Memastikan struktur data dan relasi antar model sudah kuat sebagai fondasi.*

- [ ] **Task 1.1: Verifikasi & Finalisasi Migrations**
  - **Konteks:** Telah ada file migration untuk `tenants`, `categories`, `products`, `orders`, `order_items`, `transactions`, `agent_conversations`, dan ekstensi `pgvector`.
  - **Action:** Review semua file migration. Pastikan foreign key (misal `tenant_id` pada seluruh tabel terkait) tersetup dengan benar. Pastikan tabel `products` memiliki kolom `embedding` dengan tipe vector untuk keperluan pgvector.
  - **Output:** Perintah `php artisan migrate:fresh --seed` berjalan sempurna tanpa error.

- [ ] **Task 1.2: Definisikan Eloquent Models & Relasinya**
  - **Konteks:** Model sudah terbuat di folder `app/Models`.
  - **Action:** Lengkapi relasi pada model `Tenant`, `Product`, `Category`, `Order`, `OrderItem`, dan `AgentConversation` (Contoh: `Tenant` hasMany `Products`, `Order` hasMany `OrderItems`). Tambahkan properti `$fillable` atau `$guarded`.
  - **Output:** Semua relasi model dapat diuji coba memanggil datanya via `php artisan tinker`.

## 🧠 Phase 2: RAG Engine & AI Core (Laravel AI SDK)
*Goal: Mengimplementasikan sistem kecerdasan inti aplikasi.*

- [ ] **Task 2.1: Implementasi Product Embedding Service**
  - **Konteks:** Sistem perlu mengubah data teks produk menjadi vektor agar bisa disimpan di PostgreSQL.
  - **Action:** Buat Action/Service class (misal `GenerateProductEmbedding`) menggunakan *Laravel AI SDK* (facade `Embeddings`). Setiap kali produk dibuat/diupdate, hasilkan vektor dari gabungan teks (nama, deskripsi, kategori, harga) dan simpan ke kolom `embedding` di database.
  - **Action:** Buat Queued Event Listener atau Job untuk menjalankan proses generate vektor ini secara *background/asynchronous*.

- [ ] **Task 2.2: Implementasi RAG Similarity Search**
  - **Konteks:** Ketika pelanggan bertanya, sistem harus mencari produk yang relevan.
  - **Action:** Buat method pada model `Product` atau Repository khusus untuk melakukan pencarian kemiripan vektor (*similarity search*) memanfaatkan operator `pgvector` membandingkan vektor dari pertanyaan pelanggan dengan vektor pada kolom `embedding` produk.

- [ ] **Task 2.3: Build AI Chat Agent**
  - **Konteks:** Agent AI bertugas untuk menjawab pertanyaan pelanggan, menangani bahasa gaul, dan mengekstrak info pesanan.
  - **Action:** Buat AI Agent class menggunakan *Laravel AI SDK*.
  - **Action:** Rancang `SystemPrompt` secara teliti. Berikan instruksi agar AI hanya menjawab berdasarkan konteks RAG yang diberikan, menggunakan bahasa sehari-hari/slang Indonesia yang natural.
  - **Action:** Integrasikan *Structured Output* (JSON) atau Tool Calling pada AI untuk mengekstrak data pesanan (Nama, Alamat, Daftar Barang) jika pembeli mengonfirmasi pesanan.

## 💬 Phase 3: WhatsApp Gateway (Twilio)
*Goal: Menghubungkan kecerdasan AI dengan platform WhatsApp.*

- [ ] **Task 3.1: Twilio Webhook Route & Controller**
  - **Konteks:** Menerima pesan masuk dari WhatsApp.
  - **Action:** Buat routing POST (misal `/api/webhook/twilio`) dan Controller untuk menangani *payload* dari webhook Twilio.
  - **Action:** Lakukan validasi request untuk memastikan keamanan (request benar-benar berasal dari server Twilio).

- [ ] **Task 3.2: Message Processing Pipeline (Asynchronous)**
  - **Konteks:** Memproses pesan yang masuk dan membalas dengan cepat (< 5 detik).
  - **Action:** Dispatch sebuah Background Job pada saat webhook Twilio dipanggil agar respons server web cepat.
  - **Action:** Di dalam Job, ambil riwayat percakapan dari `agent_conversations` untuk mempertahankan memori chat.
  - **Action:** Teruskan pesan pelanggan ke fungsi RAG Search (Task 2.2) dan masukkan hasilnya ke AI Agent (Task 2.3).
  - **Action:** Simpan pesan masuk pelanggan dan respons AI ke dalam tabel `agent_conversations`.

- [ ] **Task 3.3: Layanan Outbound Twilio**
  - **Action:** Buat service atau class khusus yang memanfaatkan SDK Twilio (atau HTTP Client) untuk mengirimkan respons balasan berupa teks ke nomor WhatsApp pelanggan.

## 🖥️ Phase 4: Owner Dashboard Backend (Laravel / Inertia API)
*Goal: Menyediakan API atau Endpoint untuk dashboard frontend.*

- [ ] **Task 4.1: Product/Knowledge Base Controllers**
  - **Konteks:** Pemilik toko perlu mengatur katalog.
  - **Action:** Buat standard CRUD controllers untuk `Product` dan `Category`. Pastikan proses simpan dan update produk memicu Job pembuatan *embedding* (Task 2.1).

- [ ] **Task 4.2: Live Chat Monitor Endpoint**
  - **Konteks:** Pemilik toko ingin melihat percakapan AI secara *real-time*.
  - **Action:** Buat controller/endpoint Inertia yang mereturn data dari tabel `agent_conversations` di-group/filter berdasarkan sesi nomor WhatsApp, diurutkan dari pesan terbaru.

- [ ] **Task 4.3: Order Management Controllers**
  - **Konteks:** Pemilik toko harus bisa memantau pesanan yang terbuat otomatis.
  - **Action:** Buat controller/endpoint yang mereturn data dari tabel `orders` lengkap dengan relasinya ke `order_items`.

## 🎨 Phase 5: Owner Dashboard Frontend (Vue.js)
*Goal: Membangun User Interface (UI) untuk pemilik bisnis.*

- [ ] **Task 5.1: Scaffold Frontend & Knowledge Base UI**
  - **Konteks:** UI untuk manajemen produk.
  - **Action:** Pastikan Vue.js dan Tailwind CSS (via Inertia) terscaffold dengan baik.
  - **Action:** Buat Vue component untuk menampilkan daftar produk.
  - **Action:** Buat form/modal untuk tambah/edit data teks produk (Nama, Deskripsi, Harga, Stok).

- [ ] **Task 5.2: Live Chat Monitor UI**
  - **Konteks:** Tampilan pantauan obrolan bot dengan pelanggan.
  - **Action:** Buat UI yang menampilkan *list* obrolan aktif (di sisi kiri) dan riwayat percakapan mendetail (di sisi kanan) menggunakan *polling* API atau Websockets.

- [ ] **Task 5.3: Orders Dashboard UI**
  - **Konteks:** Tampilan data pesanan.
  - **Action:** Buat komponen Data Table Vue untuk menampilkan daftar pesanan yang berhasil diconvert oleh bot beserta nominal dan detail pelanggannya.

## 🚀 Phase 6: Finalization & Quality Assurance
- [ ] **Task 6.1: Konfigurasi Queue & Pekerja Latar Belakang**
  - Pastikan sistem Queue Laravel dikonfigurasi (`database` atau `redis`) dan jalankan *queue worker* untuk memverifikasi Job berjalan lancar.
- [ ] **Task 6.2: E2E Testing Webhook**
  - Lakukan simulasi webhook dari Twilio via Postman/Insomnia/ngrok untuk memverifikasi keseluruhan alur: (Pesan Masuk -> RAG -> AI Generate -> Simpan Database -> Kirim Pesan Balasan).
- [ ] **Task 6.3: Code Formatting & Standarisasi**
  - Jalankan perintah `vendor/bin/pint` untuk menstandarisasi seluruh format kode backend sesuai gaya penulisan Laravel.
