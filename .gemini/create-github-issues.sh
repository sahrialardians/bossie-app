#!/bin/bash

# Script ini digunakan untuk membuat GitHub Issues secara otomatis berdasarkan TASK.md
# Pastikan Anda sudah menginstall GitHub CLI (gh) dan sudah login dengan menjalankan:
# gh auth login

echo "Mulai membuat GitHub Issues untuk project Bossie AI Assistant..."

# ---------------------------------------------------------
# Phase 1: Database & Core Models
# ---------------------------------------------------------

gh issue create \
  --title "[Phase 1] Task 1.1: Verifikasi & Finalisasi Migrations" \
  --label "enhancement" \
  --body "## Konteks
Telah ada file migration untuk \`tenants\`, \`categories\`, \`products\`, \`orders\`, \`order_items\`, \`transactions\`, \`agent_conversations\`, dan ekstensi \`pgvector\`.

## Action & Implementasi
1. Review semua file migration di folder \`database/migrations/\`.
2. Pastikan foreign key (misal \`tenant_id\` pada seluruh tabel terkait) ter-setup dengan benar menggunakan standar Laravel (contoh: \`\$table->foreignId('tenant_id')->constrained()->cascadeOnDelete();\`).
3. **Penting:** Pastikan tabel \`products\` memiliki kolom \`embedding\` dengan tipe vector. Jika menggunakan package pihak ketiga untuk pgvector, gunakan tipe kolom yang sesuai (misal: \`\$table->vector('embedding', 1536);\`).
4. Pastikan file migration ekstensi pgvector berjalan sebelum tabel \`products\`.

## Acceptance Criteria (Output)
- Perintah \`php artisan migrate:fresh --seed\` berjalan lancar 100% tanpa error."

gh issue create \
  --title "[Phase 1] Task 1.2: Definisikan Eloquent Models & Relasinya" \
  --label "enhancement" \
  --body "## Konteks
Model sudah terbuat di folder \`app/Models\` namun relasi antar model mungkin belum lengkap.

## Action & Implementasi
1. Buka semua model: \`Tenant\`, \`Product\`, \`Category\`, \`Order\`, \`OrderItem\`, dan \`AgentConversation\`.
2. Tambahkan properti \`\$guarded = ['id'];\` atau definisikan \`\$fillable\` secara eksplisit pada setiap model untuk mengizinkan mass-assignment.
3. Definisikan method relasi berikut (dan method sebaliknya di model terkait):
   - \`Tenant\` hasMany \`Product\`, \`Order\`, \`Category\`, \`AgentConversation\`
   - \`Category\` hasMany \`Product\`
   - \`Order\` hasMany \`OrderItem\`
   - \`Order\` hasOne \`Transaction\`
4. Pastikan penulisan return type-hinting pada method relasi tepat (misal: \`public function products(): HasMany\`).

## Acceptance Criteria (Output)
- Seluruh pemanggilan relasi berfungsi saat dites di \`php artisan tinker\` (misal: \`User::first()->tenant->products\`)."

# ---------------------------------------------------------
# Phase 2: RAG Engine & AI Core
# ---------------------------------------------------------

gh issue create \
  --title "[Phase 2] Task 2.1: Implementasi Product Embedding Service" \
  --label "enhancement" \
  --body "## Konteks
Sistem perlu mengubah data teks (informasi produk) menjadi representasi angka (vektor) agar AI bisa mencari kemiripan teks via PostgreSQL.

## Action & Implementasi
1. Buat Service atau Action class, misalnya \`app/Actions/GenerateProductEmbedding.php\`.
2. Manfaatkan Laravel AI SDK (misal Facade \`Embeddings\`) untuk melakukan hit ke API OpenAI/Gemini/dll.
3. Format teks produk yang akan di-embed: Gabungkan Nama, Deskripsi, Kategori, dan Harga menjadi 1 string paragraf (contoh: \`\"Produk: Sepatu Nike, Kategori: Sepatu Pria, Harga: 500000. Deskripsi: Nyaman dipakai...\"\`).
4. Generate vektor untuk teks tersebut, lalu simpan array float hasilnya ke kolom \`embedding\` milik model \`Product\`.
5. Buat sebuah Laravel Job (\`php artisan make:job ProcessProductEmbedding\`) agar service ini dipanggil secara asinkron (background) via Queue setiap kali produk baru dibuat (Event \`created\`) atau diupdate (Event \`updated\`).

## Acceptance Criteria (Output)
- Ketika produk baru dibuat, kolom \`embedding\` otomatis terisi vektor setelah beberapa saat tanpa membuat request web menjadi lambat."

gh issue create \
  --title "[Phase 2] Task 2.2: Implementasi RAG Similarity Search" \
  --label "enhancement" \
  --body "## Konteks
Ketika pelanggan bertanya (\"Ada sepatu warna hitam?\"), sistem harus mencari produk di database yang memiliki jarak vektor terdekat dengan pertanyaan pelanggan.

## Action & Implementasi
1. Gunakan Laravel AI SDK atau Raw DB query untuk mencari produk terdekat.
2. Jika menggunakan query raw dengan ekstensi pgvector, implementasikan method misal \`Product::searchSimilar(\$vector, \$tenantId)\` yang menjalankan query \`ORDER BY embedding <-> ? LIMIT 5\`.
3. Filter pencarian HANYA pada \`tenant_id\` yang bersangkutan (toko yang sedang ditanya).
4. Return hasil pencarian dalam bentuk Collection berisi nama dan detail produk.

## Acceptance Criteria (Output)
- Terdapat method yang bisa menerima input teks pertanyaan (yang telah di-embed jadi vektor), dan mengembalikan daftar 3-5 produk paling relevan."

gh issue create \
  --title "[Phase 2] Task 2.3: Build AI Chat Agent" \
  --label "enhancement" \
  --body "## Konteks
Inilah otak utama asisten virtual. AI bertugas merangkai jawaban berdasar konteks produk yang didapat dari RAG, serta mengekstrak informasi pemesanan.

## Action & Implementasi
1. Buat class Agent menggunakan Laravel AI SDK (di \`app/Ai/Agents/BusinessAssistant.php\`).
2. Susun \`SystemPrompt\` yang ketat:
   - *\"Kamu adalah asisten WhatsApp toko. Jawab menggunakan bahasa sehari-hari/slang Indonesia yang ramah.\"*
   - *\"HANYA jawab berdasarkan informasi konteks produk yang diberikan. Jika tidak ada, bilang kosong. Jangan halusinasi.\"*
3. Implementasikan fitur *Tool Calling* atau *Structured Output* (JSON mode) jika sistem mendeteksi pelanggan menyatakan \"Ya, saya mau pesan\".
   - Ekstrak: Nama, Alamat, dan Item yang mau dibeli.
4. Jika data berhasil diekstrak, panggil service untuk menyimpan ke tabel \`orders\` dan \`order_items\`.

## Acceptance Criteria (Output)
- Agent bisa di-test lewat \`artisan tinker\` atau controller khusus, merespon sesuai persona, dan mampu me-return JSON format ketika intent pemesanan terdeteksi."

# ---------------------------------------------------------
# Phase 3: WhatsApp Gateway (Twilio)
# ---------------------------------------------------------

gh issue create \
  --title "[Phase 3] Task 3.1: Twilio Webhook Route & Controller" \
  --label "enhancement" \
  --body "## Konteks
Sistem butuh endpoint untuk menerima request POST dari server Twilio ketika ada pelanggan yang mengirim chat WhatsApp ke nomor bisnis.

## Action & Implementasi
1. Tambahkan route POST \`/api/webhook/twilio\` di \`routes/api.php\` (atau \`web.php\` tanpa CSRF jika diperlukan).
2. Buat \`TwilioWebhookController\`.
3. Ambil data \`From\` (Nomor Pelanggan), \`To\` (Nomor Bisnis / Tenant Identifier), dan \`Body\` (Isi Pesan).
4. Implementasikan *Middleware* atau validasi signature Twilio untuk memastikan keamanan endpoint agar tidak bisa ditembak sembarangan.

## Acceptance Criteria (Output)
- Webhook dapat menerima request dari Postman/ngrok dan mereturn HTTP 200 OK."

gh issue create \
  --title "[Phase 3] Task 3.2: Message Processing Pipeline (Async)" \
  --label "enhancement" \
  --body "## Konteks
Memproses pesan AI memakan waktu. Webhook harus cepat memberikan HTTP 200 ke Twilio, maka proses pemikiran AI harus berjalan di Background Job.

## Action & Implementasi
1. Dari Controller Webhook (Task 3.1), dispatch sebuah job: \`ProcessIncomingWhatsAppMessage::dispatch(\$payload)\`.
2. Di dalam Job tersebut:
   - Ambil data \`Tenant\` berdasarkan nomor tujuan.
   - Ambil riwayat percakapan sebelumnya dari tabel \`agent_conversations\` agar AI punya memori percakapan.
   - Panggil Embeddings untuk mengubah pesan masuk menjadi vektor.
   - Panggil fungsi similarity search (Task 2.2) untuk mencari produk terkait.
   - Masukkan riwayat obrolan + konteks produk + pesan baru ke AI Agent (Task 2.3).
3. Simpan pesan pelanggan dan balasan AI ke tabel \`agent_conversations\`.

## Acceptance Criteria (Output)
- Controller langsung return 200. Job berhasil menjalankan logic AI di background."

gh issue create \
  --title "[Phase 3] Task 3.3: Layanan Outbound Twilio" \
  --label "enhancement" \
  --body "## Konteks
Setelah AI selesai berfikir dan menghasilkan teks jawaban, sistem harus mengirimnya kembali ke WhatsApp pelanggan via API Twilio.

## Action & Implementasi
1. Buat class Service (misal \`TwilioWhatsAppService\`).
2. Gunakan Twilio PHP SDK (atau \`Http::post()\` biasa) untuk menembak endpoint Twilio Messaging API.
3. Fungsi ini dipanggil pada baris terakhir dari Job \`ProcessIncomingWhatsAppMessage\` (Task 3.2).
4. Gunakan kredensial (Account SID, Auth Token) dari \`.env\`.

## Acceptance Criteria (Output)
- Pesan berhasil terkirim ke WhatsApp pelanggan (bisa dites melalui sandbox Twilio)."

# ---------------------------------------------------------
# Phase 4: Owner Dashboard Backend
# ---------------------------------------------------------

gh issue create \
  --title "[Phase 4] Task 4.1: Product & Knowledge Base Controllers" \
  --label "enhancement" \
  --body "## Konteks
Pemilik toko (Tenant) perlu antarmuka web untuk mengatur isi katalog (Knowledge Base) mereka.

## Action & Implementasi
1. Buat \`ProductController\` (Resource Controller).
2. Di method \`index\`, return data produk milik \`auth()->user()->tenant_id\` menggunakan Inertia \`render\`.
3. Di method \`store\` dan \`update\`, validasi input (nama, harga, deskripsi).
4. **Penting:** Setelah data di-save/update, trigger Job \`ProcessProductEmbedding\` (Task 2.1) agar vektor selalu *up-to-date*.
5. Di method \`destroy\`, hapus produk.

## Acceptance Criteria (Output)
- Terdapat endpoint \`/products\` yang berfungsi penuh untuk CRUD dan memicu pembuatan vektor RAG."

gh issue create \
  --title "[Phase 4] Task 4.2: Live Chat Monitor Endpoint" \
  --label "enhancement" \
  --body "## Konteks
Owner ingin melihat percakapan yang sedang berlangsung antara AI dan pelanggannya secara *real-time* atau *near real-time*.

## Action & Implementasi
1. Buat \`ChatMonitorController\`.
2. Buat query untuk mengambil daftar nomor pelanggan yang chat dalam 24 jam terakhir dari tabel \`agent_conversations\`, distinct/group berdasarkan nomor pelanggan (\`from_number\`).
3. Buat endpoint untuk mengambil history chat mendetail dari satu nomor pelanggan tertentu.
4. Kembalikan data menggunakan Inertia.js.

## Acceptance Criteria (Output)
- API/Endpoint sukses me-return array percakapan yang diurutkan berdasarkan waktu (terlama ke terbaru untuk flow chat)."

gh issue create \
  --title "[Phase 4] Task 4.3: Order Management Controllers" \
  --label "enhancement" \
  --body "## Konteks
Owner harus bisa memantau dan memproses pesanan yang berhasil dicetak otomatis oleh AI dari WhatsApp.

## Action & Implementasi
1. Buat \`OrderController\`.
2. Ambil data dari tabel \`orders\` (milik tenant yang sedang login) beserta relasi \`order_items\`-nya (menggunakan eager loading \`with('orderItems')\`).
3. Sediakan fitur sederhana untuk update status order (contoh: dari \`pending\` menjadi \`processing\` atau \`completed\`).

## Acceptance Criteria (Output)
- Data order dan detail barang pesanan tampil melalui endpoint Inertia."

# ---------------------------------------------------------
# Phase 5: Owner Dashboard Frontend
# ---------------------------------------------------------

gh issue create \
  --title "[Phase 5] Task 5.1: Scaffold Frontend & Knowledge Base UI" \
  --label "enhancement" \
  --body "## Konteks
Membuat tampilan web (Vue.js + Tailwind) untuk manajemen produk (Knowledge Base).

## Action & Implementasi
1. Setup layout utama dashboard (Sidebar/Navbar).
2. Buat halaman \`resources/js/Pages/Products/Index.vue\`.
3. Tampilkan Data Table (Tabel Produk) menggunakan komponen Tailwind sederhana.
4. Buat Modal/Form (bisa menggunakan komponen bawaan Breeze/Jetstream) untuk tambah data produk (Form input: Nama, Deskripsi, Harga, Stok).
5. Sambungkan form ke endpoint \`POST /products\` menggunakan \`router.post\` dari Inertia.

## Acceptance Criteria (Output)
- Halaman UI interaktif, bisa render daftar produk, tambah produk baru tanpa full page reload."

gh issue create \
  --title "[Phase 5] Task 5.2: Live Chat Monitor UI" \
  --label "enhancement" \
  --body "## Konteks
Tampilan untuk memantau obrolan AI dengan pelanggan layaknya aplikasi WhatsApp Web.

## Action & Implementasi
1. Buat halaman \`resources/js/Pages/Chats/Index.vue\`.
2. Layout dibagi 2 kolom:
   - Kolom kiri: List kontak/nomor HP pelanggan yang aktif chat.
   - Kolom kanan: *Bubble chat* history percakapan antara pelanggan dan asisten AI.
3. Fetch data chat menggunakan endpoint dari Task 4.2.
4. (Opsional/Nice to have) Implementasikan *polling* (misal \`setInterval\` setiap 3 detik \`router.reload({ only: ['chats'] })\`) agar chat terlihat masuk secara *real-time*.

## Acceptance Criteria (Output)
- Owner bisa nge-klik nomor di sebelah kiri, lalu riwayat obrolannya muncul di sebelah kanan dengan visual chat bubble."

gh issue create \
  --title "[Phase 5] Task 5.3: Orders Dashboard UI" \
  --label "enhancement" \
  --body "## Konteks
UI untuk menampilkan tabel transaksi/pesanan.

## Action & Implementasi
1. Buat halaman \`resources/js/Pages/Orders/Index.vue\`.
2. Buat tabel berisi list order (ID Pesanan, Tanggal, Nama Pelanggan, Total Harga, Status).
3. Tambahkan tombol \"View Details\" yang akan membuka Modal menampilkan daftar barang (\`order_items\`) dan alamat pengiriman yang diekstrak AI.
4. Tambahkan tombol untuk mengubah status pesanan.

## Acceptance Criteria (Output)
- Owner bisa melihat rincian pemesanan yang dibuat oleh bot."

# ---------------------------------------------------------
# Phase 6: Finalization & Quality Assurance
# ---------------------------------------------------------

gh issue create \
  --title "[Phase 6] Task 6.1-6.3: Finalization, Queue & E2E Testing" \
  --label "enhancement" \
  --body "## Konteks
Persiapan sebelum aplikasi diserahkan atau di-deploy.

## Action & Implementasi
1. **Queue Setup:** Pastikan file \`.env\` memiliki \`QUEUE_CONNECTION=database\` (atau redis), lalu pastikan tabel jobs sudah ada. Uji dengan menjalankan \`php artisan queue:work\`.
2. **E2E Testing:** Simulasikan request webhook (contoh JSON dari Twilio) via Postman/ngrok ke endpoint lokal. Cek apakah:
   - Request di-return 200 cepat.
   - Job masuk antrean dan dieksekusi.
   - AI membalas pesan di HP/sandbox.
3. **Standarisasi Code:** Jalankan perintah formatter \`vendor/bin/pint\` di terminal untuk merapikan semua file PHP sesuai standar Laravel.

## Acceptance Criteria (Output)
- Pekerja *background* jalan mulus, simulasi obrolan bot berhasil end-to-end, seluruh code tersusun rapi tanpa issue linting."

echo "Selesai membuat script! Silakan jalankan script ini di terminal Anda dengan mengetikkan: bash .gemini/create-github-issues.sh"
