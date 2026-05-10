<?php

namespace App\Models;

use App\Jobs\ProcessProductEmbedding;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Facades\DB;

#[Fillable(['tenant_id', 'category_id', 'title', 'description', 'price', 'stock', 'metadata'])]
class Product extends Model
{
    use HasUuids;

    public $incrementing = false;
    protected $keyType = 'string';

    protected $casts = [
        'price' => 'decimal:2',
        'metadata' => 'array',
    ];

    protected static function booted(): void
    {
        static::created(fn (Product $product) => ProcessProductEmbedding::dispatch($product));
        static::updated(fn (Product $product) => ProcessProductEmbedding::dispatch($product));
    }

    public function scopeSearchSimilar(Builder $query, array $vector, string $tenantId): Builder
    {
        return $query->where('tenant_id', $tenantId)
            ->orderByRaw('embedding <-> ?::vector', [json_encode($vector)]);
    }

    public function tenant(): BelongsTo
    {
        return $this->belongsTo(Tenant::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function orderItems(): HasMany
    {
        return $this->hasMany(OrderItem::class);
    }
}
