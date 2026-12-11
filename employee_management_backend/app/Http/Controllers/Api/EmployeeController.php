<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Employee;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class EmployeeController extends Controller
{
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:150'],
            'email' => ['required', 'email', 'max:255', 'unique:employees,email'],
            'phone' => ['nullable', 'digits:10'],
            'department' => ['required', 'string', 'max:100'],
            'designation' => ['required', 'string', 'max:100'],
            'date_of_joining' => ['required', 'date', 'before_or_equal:today'],
            'status' => ['required', 'in:active,inactive'],
        ]);

        $employee = DB::transaction(function () use ($validated): Employee {
            $employee = Employee::query()->create(array_merge($validated, [
                'employee_code' => 'TMP'.Str::random(27),
            ]));

            $employee->employee_code = 'EMP'.str_pad(
                (string) $employee->getKey(),
                3,
                '0',
                STR_PAD_LEFT
            );
            $employee->save();

            return $employee;
        });

        return response()->json([
            'success' => true,
            'message' => 'Employee created successfully.',
            'data' => $this->employeeData($employee),
        ], 201);
    }

    public function index(): JsonResponse
    {
        $employees = Employee::query()
            ->orderBy('id', 'asc')
            ->get()
            ->map(fn (Employee $employee): array => $this->employeeData($employee));

        return response()->json([
            'success' => true,
            'message' => 'Employees retrieved successfully.',
            'total' => $employees->count(),
            'data' => $employees,
        ], 200);
    }

    private function employeeData(Employee $employee): array
    {
        $fiveYearAnniversary = Carbon::parse($employee->date_of_joining)->addYears(5);
        $isHighlighted =
            $employee->status === 'active' &&
            $fiveYearAnniversary->lt(Carbon::today());

        return [
            'id' => $employee->id,
            'employee_code' => $employee->employee_code,
            'name' => $employee->name,
            'email' => $employee->email,
            'phone' => $employee->phone,
            'department' => $employee->department,
            'designation' => $employee->designation,
            'date_of_joining' => $employee->date_of_joining->toDateString(),
            'status' => $employee->status,
            'is_highlighted' => $isHighlighted,
        ];
    }
}
