<?php

namespace App\Jobs;

use App\Actions\GenerateProductEmbedding;
use App\Models\Product;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class ProcessProductEmbedding implements ShouldQueue
{
    use Queueable;

    public function __construct(public Product $product)
    {
    }

    public function handle(GenerateProductEmbedding $action): void
    {
        $action->handle($this->product);
    }
}
