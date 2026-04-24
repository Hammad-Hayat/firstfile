<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class ServicesSeeder extends Seeder
{
    public function run(): void
    {
        $now = now();
        DB::table('services')->insert([
            ['slug' => 'cleaning',     'name' => 'DPF Deep Cleaning',    'description' => 'Thermal & ultrasonic filter cleaning.',        'price_from' => 249.00, 'icon' => '🧼', 'duration_minutes' => 240, 'is_active' => true, 'sort_order' => 1, 'created_at' => $now, 'updated_at' => $now],
            ['slug' => 'diagnostics',  'name' => 'Diagnostics',          'description' => 'Full ECU scan and pressure-sensor analysis.',  'price_from' =>  89.00, 'icon' => '🔧', 'duration_minutes' =>  60, 'is_active' => true, 'sort_order' => 2, 'created_at' => $now, 'updated_at' => $now],
            ['slug' => 'regeneration', 'name' => 'Forced Regeneration',  'description' => 'Professional active regeneration cycle.',       'price_from' => 149.00, 'icon' => '🔥', 'duration_minutes' => 120, 'is_active' => true, 'sort_order' => 3, 'created_at' => $now, 'updated_at' => $now],
            ['slug' => 'flow-test',    'name' => 'DPF Flow Testing',     'description' => 'Back-pressure and flow testing with PDF report.', 'price_from' => 59.00, 'icon' => '🧪', 'duration_minutes' =>  45, 'is_active' => true, 'sort_order' => 4, 'created_at' => $now, 'updated_at' => $now],
            ['slug' => 'sensors',      'name' => 'Sensor & EGR Service', 'description' => 'Sensor replacement and EGR cleaning.',          'price_from' => 129.00, 'icon' => '🛠️', 'duration_minutes' => 90,  'is_active' => true, 'sort_order' => 5, 'created_at' => $now, 'updated_at' => $now],
            ['slug' => 'fleet',        'name' => 'Fleet Servicing',      'description' => 'Custom pricing for 5+ vehicle fleets.',         'price_from' => null,   'icon' => '🚚', 'duration_minutes' => 0,   'is_active' => true, 'sort_order' => 6, 'created_at' => $now, 'updated_at' => $now],
        ]);
    }
}
