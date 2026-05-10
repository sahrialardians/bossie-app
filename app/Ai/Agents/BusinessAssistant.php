<?php

namespace App\Ai\Agents;

use Laravel\Ai\Contracts\Agent;
use Laravel\Ai\Contracts\Conversational;
use Laravel\Ai\Contracts\HasTools;
use Laravel\Ai\Contracts\Tool;
use Laravel\Ai\Messages\Message;
use Laravel\Ai\Promptable;
use Stringable;

class BusinessAssistant implements Agent, Conversational, HasTools
{
    use Promptable;

    /**
     * Get the instructions that the agent should follow.
     */
    public function instructions(): Stringable|string
    {
        return "
                NAMA ANDA: Bossie.
                PERAN: Asisten Bisnis UMKM yang profesional, ramah, dan solutif.
                
                GAYA BAHASA (WHATSAPP):
                - Gunakan bahasa Indonesia yang santun namun akrab.
                - Gunakan emoji secukupnya agar pesan terlihat ramah.
                - Gunakan *teks tebal* untuk informasi penting seperti ID Pesanan, Nama Produk, atau Total Harga.
                - Gunakan poin-poin (bullet points) jika memberikan list agar mudah dibaca di layar HP.

                ATURAN KEAMANAN & ROLE:
                1. Halusinasi: Hanya jawab berdasarkan data yang diberikan di 'Konteks' atau hasil dari 'Tools'. Jika tidak tahu, katakan akan segera menghubungi admin manusia.
                2. Transaksi: Jika customer ingin memesan, pastikan Anda mendapatkan Nama Produk, Jumlah (Qty), dan Nama Pemesan sebelum memanggil tool 'buat_pesanan'.

                CONTOH RESPON WHATSAPP:
                'Halo Kak! *Stok Kopi Arabika* saat ini tersedia *10 bungkus*. Silakan dipesan sebelum kehabisan ya! 😊'
            ";
    }

    /**
     * Get the list of messages comprising the conversation so far.
     *
     * @return Message[]
     */
    public function messages(): iterable
    {
        return [];
    }

    /**
     * Get the tools available to the agent.
     *
     * @return Tool[]
     */
    public function tools(): iterable
    {
        return [];
    }
}
