<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['tenant_id', 'name', 'slug', 'description'])]
class Category extends Model
{
    use HasUuids;

    protected $keyType = 'string';
    public $incrementing = false;
}
