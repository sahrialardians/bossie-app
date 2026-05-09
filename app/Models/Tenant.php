<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['user_id', 'name', 'whatsapp_number', 'twilio_sid', 'timezone'])]
class Tenant extends Model
{
    use HasUuids;

    protected $keyType = 'string';
    public $incrementing = false;
}
