<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['tenant_id', 'customer_name', 'total_amount', 'shipping_address', 'order_status'])]
class Order extends Model
{
    use HasUuids;

    protected $keyType = 'string';
    public $incrementing = false;
}
