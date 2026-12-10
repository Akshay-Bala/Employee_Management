
<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\EmployeeController;

// Employee listing API
Route::get('/employees', [EmployeeController::class, 'index']);

// Default authenticated user API
Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');
