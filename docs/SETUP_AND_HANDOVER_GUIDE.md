# Employee Management Application

## Setup and Handover Guide

This guide explains how to clone, configure, run, and verify the
Employee Management application on a developer workstation. Replace all
example configuration values with values appropriate to your
environment.

## 1. Repository and application overview

Repository: https://github.com/Akshay-Bala/Employee_Management

The repository contains two projects:

-   `employee_management_backend`: Laravel REST API. It validates
    employee data and reads from/writes to MySQL.
-   `employee_management_flutter`: Flutter client. It communicates with
    Laravel; it does not connect directly to MySQL.

### Current implemented employee operations

  Method   Endpoint           Purpose
  -------- ------------------ --------------------
  GET      `/api/employees`   List employees
  POST     `/api/employees`   Create an employee

Employee details, update, and delete endpoints are not implemented in
the current backend version.

## 2. Prerequisites

Install the following on the development computer:

-   Git
-   PHP 8.3 and Composer
-   MySQL Server (the project was developed with MySQL 8.4)
-   MySQL Workbench (optional)
-   Flutter and the Dart SDK version required by
    `employee_management_flutter/pubspec.yaml`
-   Android emulator or a supported desktop/web target

The MySQL port is installation-specific. Common ports include `3306`;
use the port configured for your MySQL Server instance.

## 3. Quick start on Windows

### 3.1 Clone the repository

``` powershell
git clone https://github.com/Akshay-Bala/Employee_Management.git
Set-Location .\Employee_Management
git checkout main
```

### 3.2 Create the database

Start the intended MySQL Server instance and create a development
database if it does not already exist:

``` sql
CREATE DATABASE employee_management
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
```

### 3.3 Configure and start Laravel

Open a terminal in the backend folder:

``` powershell
Set-Location .\employee_management_backend
composer install
Copy-Item .env.example .env
php artisan key:generate
```

If `.env` already exists, do not overwrite it. Edit its database
settings instead. Example values:

``` env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=employee_management
DB_USERNAME=your_database_username
DB_PASSWORD=your_database_password
```

Use the host, port, database, username, and password configured for your
own MySQL instance. Do not commit or share `.env`.

Then run:

``` powershell
php artisan config:clear
php artisan migrate
php artisan migrate:status
```

Optionally add sample employees to a development database:

``` powershell
php artisan db:seed --class=EmployeeSeeder
```

The seeder is intended for local demonstration. Do not run it against a
company or production database without approval.

Start Laravel:

``` powershell
php artisan serve --host=0.0.0.0 --port=8000
```

Keep this terminal open while using the app. Binding to `0.0.0.0` allows
other reachable devices, such as an Android emulator or phone, to
connect. Use a trusted network and configure the firewall appropriately.

### 3.4 Verify the API

In a separate terminal:

``` powershell
Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/employees' `
  -Method Get -Headers @{ Accept = 'application/json' }
```

The list response includes `success`, `message`, `total`, and `data`.
Each employee record includes fields such as:

``` json
{
  "id": 1,
  "employee_code": "EMP001",
  "name": "Example Employee",
  "email": "employee@example.com",
  "phone": null,
  "department": "Engineering",
  "designation": "Developer",
  "date_of_joining": "2019-01-10",
  "status": "active",
  "is_highlighted": true
}
```

`is_highlighted` is true only when the employee is active and has
completed more than five full years of service. Laravel calculates this
value; Flutter uses it for styling.

### 3.5 Install and run Flutter

Open another terminal:

``` powershell
Set-Location .\employee_management_flutter
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

Keep the Laravel terminal running while using Flutter.

## 4. API base URLs

The default URL depends on the target:

  -----------------------------------------------------------------------
  Target                              Base URL
  ----------------------------------- -----------------------------------
  Android emulator                    `http://10.0.2.2:8000/api/`

  Windows desktop / browser on the    `http://127.0.0.1:8000/api/`
  development computer                

  Physical Android device             Use the development computer's
                                      reachable LAN IP
  -----------------------------------------------------------------------

`10.0.2.2` is a special Android emulator address that routes to the
development computer. Inside the emulator, `127.0.0.1` refers to the
emulator itself.

For a physical phone, connect the phone and computer to a network that
permits communication. Start Laravel so it listens on a reachable
interface, allow the port through the firewall as appropriate, and
provide the computer's actual LAN IP. Example only:

``` powershell
flutter run --dart-define=EMPLOYEE_API_BASE_URL=http://192.168.1.20:8000/api/
```

Replace the example IP with the actual address of the development
computer.

## 5. Connect to a company-hosted backend

The Flutter API base URL can be configured at run time:

``` powershell
flutter run --dart-define=EMPLOYEE_API_BASE_URL=https://api.company.example/api/
```

The company backend must expose the expected API contract:

-   `GET /api/employees` returns JSON with `success: true` and `data` as
    a list.
-   Each employee record contains the required employee fields and a
    boolean `is_highlighted`.
-   `POST /api/employees` accepts employee fields and returns the
    created employee under `data`.
-   The backend generates employee codes and calculates
    `is_highlighted`.

The current Flutter API requests do not add authentication tokens.
Before connecting to a public or production service, agree on
authentication, authorization, network access, and API security with the
service owner. Never place database passwords or API secrets in Flutter
source code or in `--dart-define`. Use HTTPS for deployed environments.

For browser targets, the API may need an appropriate CORS policy. Local
HTTP settings are for development only.

## 6. Current application functionality

The current application:

-   Loads and displays employee records.
-   Displays loading, error, and empty states.
-   Highlights records only when the API returns `is_highlighted: true`.
-   Creates an employee and refreshes the directory after a successful
    response.
-   Displays backend validation errors and validates phone length in the
    form.

Employee details, editing, deleting, pagination, and authentication are
not implemented in the current application.

## 7. Troubleshooting

  -----------------------------------------------------------------------
  Symptom                             What to check
  ----------------------------------- -----------------------------------
  Database connection failure         Confirm MySQL Server is running and
                                      `.env` values match the intended
                                      server. Run
                                      `php artisan config:clear`.

  `employees` table missing           Run `php artisan migrate` from the
                                      backend directory.

  API connection refused              Confirm Laravel is running on port
                                      `8000`. Use `10.0.2.2` for an
                                      Android emulator.

  API returns 404                     Confirm the base URL includes
                                      `/api/` and the endpoint is
                                      `/employees`.

  API returns 422                     Read `message` and field-level
                                      `errors`; check required fields,
                                      unique email, phone format, status,
                                      and joining date.

  Flutter web request blocked         Check the backend CORS
                                      configuration and browser API URL.

  Local HTTP fails on Android release Use an HTTPS API URL with a valid
                                      certificate for release builds.
  -----------------------------------------------------------------------

Run tests only against a dedicated test database. Do not run destructive
test migrations against a production database.

## 8. Handover and credential handling

-   Share the repository URL and branch (`main`); do not share `.env`.
-   Each developer should create their own `.env` from `.env.example`
    and enter credentials approved for their environment.
-   Keep MySQL credentials on the backend host. Flutter communicates
    with Laravel and must never connect directly to MySQL.
-   Use a separate development database when experimenting with
    migrations or sample data.
-   Before deployment, agree on the production API URL, HTTPS/TLS, CORS
    (if web), authentication, authorization, and database account
    permissions.

------------------------------------------------------------------------

**End of handover guide**
