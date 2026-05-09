<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['tenant_id', 'order_id', 'payment_method', 'amount', 'payment_status', 'proof_of_payment_url', 'paid_at'])]
class Transaction extends Model
{
    use HasUuids;

    protected $keyType = 'string';
    public $incrementing = false;
}
