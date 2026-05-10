<?php

namespace App\Console\Commands;

use App\Models\Product;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;
use Laravel\Ai\Facades\Embeddings;

#[Signature('bossie:test-rag {query} {tenant_id}')]
#[Description('Test RAG similarity search for a given query and tenant.')]
class TestRagCommand extends Command
{
    public function handle(): void
    {
        $query = $this->argument('query');
        $tenantId = $this->argument('tenant_id');

        $this->info("Embedding query: '$query'...");
        $vector = Embeddings::embed($query);

        $this->info("Searching for similar products...");
        $products = Product::searchSimilar($vector, $tenantId)->limit(3)->get();

        if ($products->isEmpty()) {
            $this->warn("No products found.");
            return;
        }

        $this->table(['ID', 'Title', 'Price'], $products->map(fn($p) => [$p->id, $p->title, $p->price]));
    }
}
