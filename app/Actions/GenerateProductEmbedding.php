<?php

namespace App\Actions;

use App\Models\Product;
use Illuminate\Support\Facades\DB;
use Laravel\Ai\Facades\Embeddings;

class GenerateProductEmbedding
{
    public function handle(Product $product): void
    {
        $text = sprintf(
            'Produk: %s, Kategori: %s, Harga: %.2f. Deskripsi: %s',
            $product->title,
            $product->category?->name ?? 'Tanpa Kategori',
            $product->price,
            $product->description ?? ''
        );

        $embedding = Embeddings::embed($text);

        DB::statement('UPDATE products SET embedding = ?::vector WHERE id = ?', [
            json_encode($embedding),
            $product->id,
        ]);
    }
}
