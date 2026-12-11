<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class EmployeeCreationTest extends TestCase
{
    use RefreshDatabase;

    public function test_valid_employee_is_created_and_returned(): void
    {
        $employee = [
            'name' => 'Anjali Nair',
            'email' => 'anjali@example.com',
            'department' => 'Human Resources',
            'designation' => 'HR Executive',
            'date_of_joining' => now()->toDateString(),
            'status' => 'active',
        ];

        $response = $this->postJson('/api/employees', $employee);

        $response->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.employee_code', 'EMP001')
            ->assertJsonPath('data.phone', null)
            ->assertJsonPath('data.is_highlighted', false);

        $this->assertDatabaseHas('employees', [
            'employee_code' => 'EMP001',
            'email' => 'anjali@example.com',
        ]);

        $this->postJson('/api/employees', [
            ...$employee,
            'email' => 'next@example.com',
        ])->assertCreated()
            ->assertJsonPath('data.employee_code', 'EMP002');
    }

    public function test_duplicate_email_is_rejected(): void
    {
        $employee = [
            'name' => 'Anjali Nair',
            'email' => 'anjali@example.com',
            'department' => 'Human Resources',
            'designation' => 'HR Executive',
            'date_of_joining' => now()->toDateString(),
            'status' => 'active',
        ];

        $this->postJson('/api/employees', $employee)->assertCreated();

        $this->postJson('/api/employees', $employee)
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['email']);
    }

    public function test_phone_must_contain_exactly_ten_digits_when_provided(): void
    {
        $this->postJson('/api/employees', [
            'name' => 'Morgan Lee',
            'email' => 'morgan@example.com',
            'phone' => '123456789',
            'department' => 'Engineering',
            'designation' => 'Developer',
            'date_of_joining' => now()->toDateString(),
            'status' => 'active',
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['phone']);
    }

    public function test_future_joining_date_and_invalid_status_are_rejected(): void
    {
        $this->postJson('/api/employees', [
            'name' => 'Morgan Lee',
            'email' => 'morgan@example.com',
            'department' => 'Engineering',
            'designation' => 'Developer',
            'date_of_joining' => now()->addDay()->toDateString(),
            'status' => 'on-leave',
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['date_of_joining', 'status']);
    }
}
