<?php

namespace App\Console\Commands;

use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;
use App\Ai\Agents\BusinessAssistant;
use Laravel\Ai\Streaming\Events\TextDelta;

#[Signature('chat')]
#[Description('Chat with your business AI assistant.')]
class AssistantChat extends Command
{
    /**
     * Execute the console command.
     */
    public function handle()
    {
        $this->info('Business Assistant Chat');
        $this->newLine();

        $assistant = BusinessAssistant::make();

        while (true) {
            $input = $this->ask('You');

            if (strtolower(trim($input)) === 'exit') {
                $this->info('Goodbye!');
                break;
            }

            $this->newLine();
            $this->comment('Thinking...');

            foreach ($assistant->stream($input) as $event) {
                if ($event instanceof TextDelta) {
                    $this->output->write($event->delta);
                }
            }

            $this->newLine(2);
        }
    }
}
