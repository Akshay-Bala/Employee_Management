<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Employee;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;

class EmployeeController extends Controller
{
    public function index(): JsonResponse
    {
        $employees = Employee::query()
            ->orderBy('id', 'asc')
            ->get()
            ->map(function (Employee $employee) {

                $fiveYearAnniversary = Carbon::parse(
                    $employee->date_of_joining
                )->addYears(5);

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
            });

        return response()->json([
            'success' => true,
            'message' => 'Employees retrieved successfully.',
            'total' => $employees->count(),
            'data' => $employees,
        ], 200);
    }
}
