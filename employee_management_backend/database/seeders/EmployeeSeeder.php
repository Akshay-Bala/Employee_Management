<?php

namespace Database\Seeders;

use App\Models\Employee;
use Illuminate\Database\Seeder;

class EmployeeSeeder extends Seeder
{
    public function run(): void
    {
        $employees = [
            [
                'employee_code' => 'EMP001',
                'name' => 'Arun Kumar',
                'email' => 'arun@example.com',
                'phone' => '9876543210',
                'department' => 'Engineering',
                'designation' => 'Flutter Developer',
                'date_of_joining' => '2019-01-10',
                'status' => 'active',
            ],
            [
                'employee_code' => 'EMP002',
                'name' => 'Rahul Nair',
                'email' => 'rahul@example.com',
                'phone' => '9876543211',
                'department' => 'Engineering',
                'designation' => 'Backend Developer',
                'date_of_joining' => '2024-05-12',
                'status' => 'active',
            ],
            [
                'employee_code' => 'EMP003',
                'name' => 'Anjali Menon',
                'email' => 'anjali@example.com',
                'phone' => '9876543212',
                'department' => 'Human Resources',
                'designation' => 'HR Executive',
                'date_of_joining' => '2018-06-15',
                'status' => 'inactive',
            ],
            [
                'employee_code' => 'EMP004',
                'name' => 'Nikhil Das',
                'email' => 'nikhil@example.com',
                'phone' => '9876543213',
                'department' => 'Engineering',
                'designation' => 'Senior Developer',
                'date_of_joining' => '2021-12-09',
                'status' => 'active',
            ],
            [
                'employee_code' => 'EMP005',
                'name' => 'Meera Thomas',
                'email' => 'meera@example.com',
                'phone' => '9876543214',
                'department' => 'Finance',
                'designation' => 'Accountant',
                'date_of_joining' => '2021-12-10',
                'status' => 'active',
            ],
        ];

        foreach ($employees as $employee) {
            Employee::updateOrCreate(
                ['employee_code' => $employee['employee_code']],
                $employee
            );
        }
    }
}
