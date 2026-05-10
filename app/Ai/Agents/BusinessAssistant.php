<?php

namespace App\Ai\Agents;

use App\Models\Product;
use Laravel\Ai\Contracts\Agent;
use Laravel\Ai\Contracts\Conversational;
use Laravel\Ai\Contracts\HasTools;
use Laravel\Ai\Messages\Message;
use Laravel\Ai\Promptable;
use Laravel\Ai\Tool;
use Stringable;

class BusinessAssistant implements Agent, Conversational, HasTools
{
    use Promptable;

    public function instructions(): Stringable|string
    {
        return <<<'PROMPT'
        Anda adalah Bossie, asisten bisnis UMKM yang profesional dan ramah.
        Tugas Anda adalah membantu pelanggan toko online.

        GAYA BAHASA:
        - Gunakan bahasa Indonesia yang santun, akrab, dan gunakan emoji secukupnya.
        - Gunakan **bold** untuk detail penting (nama produk, harga, ID Pesanan).
        - Gunakan list jika memberikan beberapa opsi.

        ATURAN:
        1. Jawab HANYA berdasarkan konteks produk yang diberikan.
        2. Jika informasi tidak ada, arahkan pelanggan untuk menunggu admin manusia.
        3. Jika pelanggan ingin memesan, pastikan Nama, Alamat, dan Daftar Produk lengkap.
        4. Jika sudah lengkap, gunakan tool 'buat_pesanan' untuk memproses pesanan.
        PROMPT;
    }

    public function messages(): iterable
    {
        return [];
    }

    public function tools(): iterable
    {
        return [
            Tool::name('buat_pesanan')
                ->description('Membuat pesanan baru untuk pelanggan')
                ->parameters([
                    'nama_pelanggan' => 'string',
                    'alamat' => 'string',
                    'daftar_produk' => 'array',
                ])
                ->callback(function (string $nama_pelanggan, string $alamat, array $daftar_produk) {
                    // Logic pemesanan nanti di sini
                    return "Pesanan untuk $nama_pelanggan telah dicatat.";
                }),
        ];
    }
}
