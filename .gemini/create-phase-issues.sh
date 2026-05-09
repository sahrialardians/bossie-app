#!/bin/bash

# Script ini digunakan untuk membuat GitHub Issues secara otomatis berdasarkan TASK.md
# Setiap issue akan merepresentasikan 1 Fase (Phase) secara utuh.

echo "Mulai membuat GitHub Issues untuk project Bossie AI Assistant (Berdasarkan Fase)..."

# ---------------------------------------------------------
# Phase 1
# ---------------------------------------------------------
gh issue create \
  --title "🏗️ [Phase 1] Database & Core Models" \
  --label "enhancement" \
  --body "## Goal
Memastikan struktur data dan relasi antar model sudah kuat sebagai fondasi aplikasi.

### 📝 Task 1.1: Verifikasi & Finalisasi Migrations
- **Konteks:** Telah ada file migration untuk \`tenants\`, \`categories\`, \`products\`, \`orders\`, \`order_items\`, \`transactions\`, \`agent_conversations\`, dan ekstensi \`pgvector\`.
- **Implementasi:** 
  1. Review semua file migration.
  2. Pastikan foreign key (misal \`tenant_id\` pada seluruh tabel terkait) tersetup dengan benar (\`constrained()->cascadeOnDelete()\`).
  3. Pastikan tabel \`products\` memiliki kolom \`embedding\` dengan tipe vector.
- **Output:** Perintah \`php artisan migrate:fresh --seed\` berjalan lancar tanpa error.

### 📝 Task 1.2: Definisikan Eloquent Models & Relasinya
- **Konteks:** Model sudah terbuat di folder \`app/Models\`.
- **Implementasi:** 
  1. Tambahkan properti \`\$guarded = ['id'];\` pada model.
  2. Lengkapi relasi pada model \`Tenant\`, \`Product\`, \`Category\`, \`Order\`, \`OrderItem\`, dan \`AgentConversation\` (Contoh: \`Tenant\` hasMany \`Products\`, \`Order\` hasMany \`OrderItems\`).
- **Output:** Semua relasi model dapat dipanggil via \`php artisan tinker\` tanpa error."

# ---------------------------------------------------------
# Phase 2
# ---------------------------------------------------------
gh issue create \
  --title "🧠 [Phase 2] RAG Engine & AI Core (Laravel AI SDK)" \
  --label "enhancement" \
  --body "## Goal
Mengimplementasikan sistem kecerdasan inti aplikasi menggunakan RAG (Retrieval-Augmented Generation).

### 📝 Task 2.1: Implementasi Product Embedding Service
- **Konteks:** Sistem mengubah teks produk menjadi vektor agar bisa disimpan di PostgreSQL.
- **Implementasi:**
  1. Buat Action class menggunakan Laravel AI SDK (facade \`Embeddings\`).
  2. Hasilkan vektor dari gabungan teks (nama, deskripsi, kategori, harga) dan simpan ke kolom \`embedding\`.
  3. Buat Job untuk menjalankan proses generate vektor secara background setiap produk dibuat/diupdate.
- **Output:** Kolom \`embedding\` terisi otomatis via antrean (Queue).

### 📝 Task 2.2: Implementasi RAG Similarity Search
- **Konteks:** Mencari produk relevan saat pelanggan bertanya.
- **Implementasi:** 
  1. Buat method pada \`Product\` untuk pencarian kemiripan vektor (*similarity search*).
  2. Gunakan operator pgvector membandingkan vektor pertanyaan pelanggan dengan kolom \`embedding\` produk difilter per \`tenant_id\`.
- **Output:** Method mengembalikan daftar 3-5 produk yang relevan.

### 📝 Task 2.3: Build AI Chat Agent
- **Konteks:** Otak bot untuk membalas chat dan mengekstrak pesanan.
- **Implementasi:**
  1. Buat AI Agent class (Laravel AI SDK).
  2. Set \`SystemPrompt\` agar menjawab sesuai konteks produk (RAG) dan menggunakan bahasa gaul.
  3. Integrasikan *Structured Output* (JSON) pada AI untuk mengekstrak data pesanan (Nama, Alamat, Item) saat intensi beli terdeteksi.
- **Output:** Agent AI mampu ngobrol dan mereturn data JSON pemesanan saat dites di tinker."

# ---------------------------------------------------------
# Phase 3
# ---------------------------------------------------------
gh issue create \
  --title "💬 [Phase 3] WhatsApp Gateway (Twilio)" \
  --label "enhancement" \
  --body "## Goal
Menghubungkan kecerdasan AI dengan platform WhatsApp via Twilio.

### 📝 Task 3.1: Twilio Webhook Route & Controller
- **Konteks:** Menerima pesan dari WhatsApp.
- **Implementasi:** 
  1. Buat routing POST \`/api/webhook/twilio\`.
  2. Buat Controller untuk menerima payload Twilio.
  3. Lakukan validasi request untuk memastikan keamanan.
- **Output:** Webhook me-return HTTP 200 saat ditembak via Postman/ngrok.

### 📝 Task 3.2: Message Processing Pipeline (Asynchronous)
- **Konteks:** Memproses pesan secara asinkron agar tidak memblokir respons webhook.
- **Implementasi:**
  1. Dispatch Background Job pada saat webhook dipanggil.
  2. Di Job, ambil riwayat chat dari \`agent_conversations\`.
  3. Panggil RAG Search (Task 2.2) dan masukkan hasilnya ke AI Agent (Task 2.3).
  4. Simpan log chat di tabel \`agent_conversations\`.
- **Output:** Respons cepat dari web server, dan bot membalas setelah delay pemrosesan Job.

### 📝 Task 3.3: Layanan Outbound Twilio
- **Konteks:** Mengirim teks balasan AI ke pelanggan.
- **Implementasi:** 
  1. Buat service menggunakan SDK Twilio / HTTP Client.
  2. Eksekusi service ini di akhir Job pemrosesan pesan (Task 3.2).
- **Output:** Chat balasan muncul di WhatsApp pengguna."

# ---------------------------------------------------------
# Phase 4
# ---------------------------------------------------------
gh issue create \
  --title "🖥️ [Phase 4] Owner Dashboard Backend (Laravel / Inertia API)" \
  --label "enhancement" \
  --body "## Goal
Menyediakan API/Endpoint backend untuk kebutuhan antarmuka dashboard pemilik toko.

### 📝 Task 4.1: Product/Knowledge Base Controllers
- **Konteks:** Owner mengatur katalog produk.
- **Implementasi:** 
  1. Buat CRUD controller \`ProductController\`.
  2. Pastikan proses insert/update memicu Job pembuatan *embedding* (Task 2.1).
- **Output:** Endpoint manajemen produk tersedia via Inertia.

### 📝 Task 4.2: Live Chat Monitor Endpoint
- **Konteks:** Owner memantau percakapan AI secara *real-time*.
- **Implementasi:** 
  1. Buat controller mengembalikan daftar riwayat obrolan dari \`agent_conversations\`.
  2. Filter berdasarkan nomor pelanggan.
- **Output:** Data chat bisa ditarik dengan format terurut waktu.

### 📝 Task 4.3: Order Management Controllers
- **Konteks:** Owner memantau pesanan yang terbuat otomatis.
- **Implementasi:** 
  1. Buat \`OrderController\` mereturn data tabel \`orders\` lengkap relasi ke \`order_items\`.
  2. Sediakan fitur update status pesanan.
- **Output:** Data pesanan tersedia untuk di-render di frontend."

# ---------------------------------------------------------
# Phase 5
# ---------------------------------------------------------
gh issue create \
  --title "🎨 [Phase 5] Owner Dashboard Frontend (Vue.js)" \
  --label "enhancement" \
  --body "## Goal
Membangun User Interface (UI) untuk pemilik bisnis menggunakan Vue.js dan Inertia.

### 📝 Task 5.1: Scaffold Frontend & Knowledge Base UI
- **Konteks:** UI untuk manajemen produk.
- **Implementasi:** 
  1. Buat halaman Vue (misal \`Products/Index.vue\`) untuk daftar produk (Data Table).
  2. Buat Form/Modal untuk Input Data (Nama, Deskripsi, Harga, Stok).
- **Output:** Owner bisa menambah dan mengubah produk via browser.

### 📝 Task 5.2: Live Chat Monitor UI
- **Konteks:** Tampilan pantauan obrolan bot layaknya WhatsApp Web.
- **Implementasi:** 
  1. Buat UI 2 kolom: List Kontak (Kiri) dan Bubble Chat (Kanan).
  2. Implementasi polling sederhana (\`router.reload\`) untuk kesan *real-time*.
- **Output:** Halaman interaktif untuk membaca history chat.

### 📝 Task 5.3: Orders Dashboard UI
- **Konteks:** Tampilan data pesanan.
- **Implementasi:** 
  1. Buat Data Table untuk daftar pesanan.
  2. Modal detail pesanan (Barang yang dibeli & alamat).
- **Output:** Owner bisa memantau dan mengubah status pesanan dari web."

# ---------------------------------------------------------
# Phase 6
# ---------------------------------------------------------
gh issue create \
  --title "🚀 [Phase 6] Finalization & Quality Assurance" \
  --label "enhancement" \
  --body "## Goal
Memastikan semua komponen berjalan lancar secara End-to-End sebelum perilisan.

### 📝 Task 6.1: Konfigurasi Queue & Pekerja Latar Belakang
- **Implementasi:** Setup \`QUEUE_CONNECTION=database\` dan jalankan worker (\`php artisan queue:work\`). Pastikan Job diproses tanpa fail.

### 📝 Task 6.2: E2E Testing Webhook
- **Implementasi:** Lakukan simulasi Webhook via Postman atau ngrok (Pesan Masuk -> RAG -> AI -> Simpan DB -> Balas). Pastikan alurnya mulus.

### 📝 Task 6.3: Code Formatting
- **Implementasi:** Jalankan \`vendor/bin/pint\` untuk menstandarisasi kode PHP. Pastikan tidak ada isu linting."

echo "Selesai membuat GitHub Issues!"
