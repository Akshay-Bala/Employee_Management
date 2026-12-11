
<?php

use App\Http\Controllers\Api\EmployeeController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

// Employee listing API
Route::get('/employees', [EmployeeController::class, 'index']);
Route::post('/employees', [EmployeeController::class, 'store']);

// Default authenticated user API
Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');
