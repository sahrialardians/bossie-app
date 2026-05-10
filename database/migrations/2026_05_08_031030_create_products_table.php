<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('products', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('tenant_id')->constrained('tenants')->onDelete('cascade');
            $table->foreignUuid('category_id')->nullable()->constrained('categories')->onDelete('set null');
            $table->string('title');
            $table->text('description')->nullable();
            $table->decimal('price', 12, 2)->default(0);
            $table->integer('stock')->default(0);
            $table->jsonb('metadata')->nullable();
            $table->timestamps();
        });

        // Kolom vector untuk menyimpan embedding Gemini (ukuran 768 untuk Gemini)
        DB::statement('ALTER TABLE products ADD COLUMN embedding vector(768)');
        
        // Index HNSW agar pencarian kesamaan (similarity search) super cepat
        DB::statement('CREATE INDEX product_embedding_idx ON products USING hnsw (embedding vector_cosine_ops)');
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('products');
    }
};
