# Product Requirements Document (PRD): Bossie AI Assistant

## 1. Project Overview
**Bossie** adalah asisten bisnis berbasis AI yang terintegrasi dengan WhatsApp. Solusi ini memungkinkan pemilik UMKM untuk mengotomatiskan layanan pelanggan, pengecekan stok, dan pencatatan pesanan menggunakan teknologi RAG (Retrieval-Augmented Generation).

*   **Visi:** Menghilangkan hambatan operasional UMKM dalam melayani chat pelanggan.
*   **Target Audiens:** Pemilik bisnis UMKM, toko online, dan bisnis jasa kelas menengah.

---

## 2. Fitur Utama (MVP Scope)

### A. AI WhatsApp Agent
*   **Contextual Response:** AI mampu menjawab pertanyaan seputar produk berdasarkan data katalog yang diunggah owner.
*   **Order Intake:** AI dapat mengenali intensi pembelian dan meminta data pelanggan (nama, alamat, pesanan) secara otomatis.
*   **Handling Slang:** Mengerti bahasa percakapan sehari-hari (Indonesia).

### B. Dashboard Owner (Vue.js)
*   **Knowledge Base Management:** Tempat mengunggah data produk (PDF, teks, atau integrasi database).
*   **Live Chat Monitor:** Melihat percakapan yang sedang berlangsung antara AI dan pelanggan.
*   **Order Management:** Tabel ringkasan pesanan yang masuk via WhatsApp untuk diproses lebih lanjut.

### C. Integrasi & Teknis
*   **WhatsApp Gateway:** Menggunakan Twilio sebagai jembatan pesan.
*   **RAG Engine:** Menggunakan Laravel AI SDK untuk proses *semantic search* pada PostgreSQL (pgvector).

---

## 3. User Flow (Alur Pengguna)

### Alur Pelanggan (WhatsApp):
1.  Pelanggan mengirim pesan: "Halo, ada stok sepatu ukuran 42?"
2.  Twilio meneruskan pesan ke Webhook Laravel.
3.  Laravel melakukan *similarity search* ke **PostgreSQL pgvector** untuk mencari data produk terkait.
4.  Laravel mengirimkan konteks produk ke LLM (via AI SDK).
5.  AI membalas: "Halo! Ya, stok ukuran 42 tersedia dalam warna Hitam dan Navy. Mau dipesankan sekarang?"

### Alur Owner (Web Dashboard):
1.  Owner login ke aplikasi Vue.js.
2.  Owner masuk ke menu "Knowledge Base" dan mengetikkan detail produk atau upload file.
3.  Sistem melakukan *embedding* otomatis ke database.
4.  Owner memantau pesanan yang masuk di tab "Orders".

---

## 4. Spesifikasi Teknis (The Stack)

*   **Backend:** Laravel 13 (API-first).
*   **Frontend:** Vue.js (Inertia.js atau SPA mode).
*   **Database:** PostgreSQL dengan ekstensi `pgvector`.
*   **Communication:** Twilio Programmable Messaging API.
*   **AI SDK:** Laravel AI SDK (untuk integrasi LLM & Vector).
*   **Infrastructure:** Background Jobs/Queues untuk menangani proses AI agar tidak *blocking*.

---

## 5. Non-Functional Requirements
*   **Latency:** Respon AI di WhatsApp diharapkan di bawah 5 detik.
*   **Accuracy:** AI harus memberikan *disclaimer* jika informasi yang dicari tidak ada dalam data katalog (mencegah halusinasi).
*   **Scalability:** Sistem mampu menangani *webhook* dari banyak nomor WhatsApp secara bersamaan.

---

## 6. Target Keberhasilan (Success Metrics)
*   **Conversion Rate:** Jumlah chat yang berakhir menjadi data di tabel `orders`.
*   **Response Time:** Kecepatan AI dalam membalas pesan dibandingkan admin manusia.
*   **Churn Rate:** Persentase pemilik bisnis yang tetap berlangganan setelah bulan pertama.

---