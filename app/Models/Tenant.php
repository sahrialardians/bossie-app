<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable(['user_id', 'name', 'whatsapp_number', 'twilio_sid', 'timezone'])]
class Tenant extends Model
{
    use HasUuids;

    public $incrementing = false;
    protected $keyType = 'string';

    public function products(): HasMany
    {
        return $this->hasMany(Product::class);
    }

    public function categories(): HasMany
    {
        return $this->hasMany(Category::class);
    }

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class);
    }

    public function agentConversations(): HasMany
    {
        return $this->hasMany(AgentConversation::class);
    }
}
