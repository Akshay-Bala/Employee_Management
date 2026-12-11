# Employee Management Application: Setup and Handover Guide

This guide explains how to clone, configure, run, and verify the current
Employee Management application. It is intended for a developer receiving the
repository and connecting it to a local or company-hosted Laravel API.

## 1. Repository and application overview

Repository: <https://github.com/Akshay-Bala/Employee_Management>

### Submission contents

| Deliverable | Location |
| --- | --- |
| Source code | `employee_management_backend/` and `employee_management_flutter/` in the repository's `main` branch |
| Project specification | [PROJECT_SPECIFICATION.md](./PROJECT_SPECIFICATION.md) |
| Setup and run instructions | This guide |

The application has two projects:

- `employee_management_backend`: Laravel REST API. It validates employee data
  and reads from/writes to MySQL.
- `employee_management_flutter`: Flutter client. It calls the Laravel API; it
  does **not** connect to MySQL directly.

The current implemented employee operations are:

| Method | Endpoint | Purpose |
| --- | --- | --- |
| `GET` | `/api/employees` | List employees |
| `POST` | `/api/employees` | Create an employee |

Employee details, update, and delete endpoints are not implemented in the
current backend.

## 2. Prerequisites

Install these tools on the development computer:

- Git
- PHP 8.3 and Composer
- MySQL Server (the local project environment used MySQL 8.4)
- MySQL Workbench (optional GUI client for MySQL)
- Flutter and the Dart SDK version required by
  `employee_management_flutter/pubspec.yaml` (Dart `^3.12.1`)
- Android emulator or a supported desktop/web target, as needed

The MySQL port is machine-specific. The original local setup used port `3307`;
many installations use `3306`. Use the port configured by the MySQL Server
instance, not a port copied blindly from this guide.

## 3. Quick start on Windows

This is the shortest path from a fresh clone to a running local app. Follow
the detailed sections below for database configuration, API checks, and
company-hosted backend setup.

1. Clone the source repository and enter its root:

   ```powershell
   git clone https://github.com/Akshay-Bala/Employee_Management.git
   Set-Location .\Employee_Management
   ```

2. Create the `employee_management` database in MySQL Workbench, then open a
   backend terminal and install/configure Laravel:

   ```powershell
   Set-Location .\employee_management_backend
   composer install
   Copy-Item .env.example .env
   php artisan key:generate
   ```

   Set the MySQL connection values in `.env` before migrating. Do not commit
   this file or share its password.

3. Create the database tables and start Laravel:

   ```powershell
   php artisan config:clear
   php artisan migrate
   php artisan serve --host=0.0.0.0 --port=8000
   ```

4. In a separate Flutter terminal, install packages and run the app:

   ```powershell
   Set-Location .\employee_management_flutter
   flutter pub get
   flutter run
   ```

   Android emulators use `http://10.0.2.2:8000/api/` by default. Windows and
   web targets use `http://127.0.0.1:8000/api/`. See Section 8 to point the app
   to a company-hosted API.

## 4. Clone the repository

In PowerShell:

```powershell
git clone https://github.com/Akshay-Bala/Employee_Management.git
Set-Location .\Employee_Management
git checkout main
```

The repository's `main` branch contains the current implementation.

## 5. Create and connect the MySQL database

MySQL Workbench is a client for the MySQL Server; Laravel connects to the
server, not to Workbench itself.

1. Start the MySQL Server service.
2. Open MySQL Workbench and connect to the intended local or company database
   server.
3. Create a development database if it does not already exist:

   ```sql
   CREATE DATABASE employee_management
     CHARACTER SET utf8mb4
     COLLATE utf8mb4_unicode_ci;
   ```

4. Use a database account appropriate for that environment. For a company
   environment, use the account and permissions approved by its database
   administrator.

For local development, Laravel's database settings go in
`employee_management_backend/.env`. This file is local and must not be
committed or shared with real passwords:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3307
DB_DATABASE=employee_management
DB_USERNAME=<your-local-database-user>
DB_PASSWORD=<your-local-database-password>
```

Change `DB_PORT`, database name, host, user, and password to match the actual
server. Replace the example placeholders; do not copy them literally. Flutter
must never receive these database credentials.

## 6. Install and configure the Laravel backend

Open a second PowerShell terminal:

```powershell
Set-Location .\Employee_Management\employee_management_backend
composer install
Copy-Item .env.example .env
php artisan key:generate
```

If `.env` already exists, do not overwrite it; edit its database settings
instead. After configuring the database settings in `.env`, run:

```powershell
php artisan config:clear
php artisan migrate
php artisan migrate:status
```

The migrations create Laravel's standard user/cache/jobs tables and the
application's `employees` table. The employee table has a generated ID,
unique employee code, name, unique email, optional phone, department,
designation, joining date, active/inactive status, and Laravel timestamps.
`is_highlighted` is calculated by the API and is not stored in MySQL.

### Optional sample employees

For a clean development database, sample employees can be inserted with:

```powershell
php artisan db:seed --class=EmployeeSeeder
```

The employee seeder defines five examples. It is not called by the default
`DatabaseSeeder`, so running `php artisan db:seed` alone does not populate
those employee examples. Avoid seeding a company or production database unless
the data owner has approved it.

### Start Laravel

For development:

```powershell
php artisan serve --host=0.0.0.0 --port=8000
```

Keep this terminal open while using the app. Binding to `0.0.0.0` makes the
server reachable from an emulator or other devices on the network; use a
trusted network and configure the computer's firewall appropriately.

Check the routes in another terminal:

```powershell
Set-Location .\Employee_Management\employee_management_backend
php artisan route:list --path=api/employees
```

The output should show `GET|HEAD api/employees` and `POST api/employees`.

## 7. Verify the API

From PowerShell on the computer running Laravel:

```powershell
Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/employees' `
  -Method Get -Headers @{ Accept = 'application/json' }
```

The list response contains `success`, `message`, `total`, and a `data` array.
Each employee in `data` has this shape:

```json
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

`is_highlighted` is true only when the employee is active and has completed
more than five full years of service. Laravel owns this business rule; Flutter
uses the returned boolean for styling.

To try employee creation against a development database, use a unique email:

```powershell
$body = @{
  name = 'Example Employee'
  email = 'example.employee@example.com'
  phone = '5551234567'
  department = 'Engineering'
  designation = 'Developer'
  date_of_joining = '2024-05-12'
  status = 'active'
} | ConvertTo-Json

Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/employees' `
  -Method Post -ContentType 'application/json' `
  -Headers @{ Accept = 'application/json' } -Body $body
```

Do not include `employee_code` in the request; Laravel generates it from the
new database ID. Phone is optional, but when supplied it must be exactly ten
digits. Required fields, email uniqueness, status, and a non-future joining
date are validated by the backend. Validation failures return HTTP `422`.

## 8. Install and run the Flutter app

Open a third terminal:

```powershell
Set-Location .\Employee_Management\employee_management_flutter
flutter pub get
flutter analyze
flutter test
```

With the Laravel server running on port `8000`, start Flutter:

```powershell
flutter devices
flutter run
```

The default API base URL depends on the target:

| Target | Default base URL |
| --- | --- |
| Android emulator | `http://10.0.2.2:8000/api/` |
| Windows, Chrome, or other non-Android target | `http://127.0.0.1:8000/api/` |

`10.0.2.2` is the Android emulator's special address for reaching the
development computer. `127.0.0.1` inside an Android emulator refers to the
emulator itself, not the computer.

For a physical phone, the Flutter app and computer must be able to reach each
other on the network. Bind Laravel to an accessible interface, allow the port
through the local firewall as appropriate, and use the computer's LAN IP:

```powershell
flutter run --dart-define=EMPLOYEE_API_BASE_URL=http://192.168.1.20:8000/api/
```

Replace the example IP with the development computer's actual address.

## 9. Connect Flutter to a company-hosted backend

The Flutter API base URL is configurable at build/run time with
`EMPLOYEE_API_BASE_URL`. For example:

```powershell
flutter run --dart-define=EMPLOYEE_API_BASE_URL=https://api.company.example/api/
```

The company backend must expose the expected routes and response contract:

- `GET /api/employees` returns JSON with `success: true` and `data` as a list.
- Each employee record contains the fields shown in the example above,
  including a boolean `is_highlighted`.
- `POST /api/employees` accepts the fields from the creation example and
  returns the created employee under `data` with a successful `success` value.
- The backend, not Flutter, generates employee codes and calculates
  `is_highlighted`.

The app's current `GET` and `POST` requests do not add authentication tokens.
The employee routes in this repository are not protected by authentication.
Before connecting to a public or production company service, the company
should decide its authentication, authorization, network, and API security
requirements. Do not put database passwords or API secrets in Flutter source
or in `--dart-define`; this option is for the API base URL, not secret storage.

For browser/web targets, the company API may also need to allow the app's
origin through its CORS configuration. For release builds, use HTTPS. The
Android project permits cleartext HTTP for local debug development; do not
rely on that for production.

## 10. What the current application does

- Loads and displays all employee records.
- Displays loading, error, and empty states, with a retry action on load
  failure.
- Highlights records only when the backend returns `is_highlighted: true`.
- Creates an employee and updates the current directory after a successful
  response.
- Displays backend validation errors and validates phone length in the form.

Employee details, editing, deleting, pagination, and authentication are not
implemented in the current application.

## 11. Troubleshooting

| Symptom | Check |
| --- | --- |
| Database connection failure | Confirm the MySQL service is running and `.env` host, port, database, and account match Workbench. Then run `php artisan config:clear`. |
| `employees` table missing | Run `php artisan migrate` from the backend directory. |
| API connection refused | Confirm Laravel is running on port `8000`; use `10.0.2.2` for an Android emulator, not `127.0.0.1`. |
| API returns 404 | Confirm the base URL includes `/api/` and the endpoint is `/employees`. |
| API returns 422 | Read the response's `message` and field-specific `errors`; check required fields, unique email, phone length, status, and joining date. |
| Flutter web request blocked | Check the backend CORS policy and the URL used by the browser. |
| Local HTTP fails on Android release | Configure an HTTPS API URL and a valid certificate; local cleartext configuration is for debug development. |

The Laravel feature tests use an in-memory SQLite database configured in
`phpunit.xml`. Run `php artisan test` only when PHP's `pdo_sqlite` extension is
available. Do not point destructive test migrations at a production database.

## 12. Handover and credential handling

- Share the repository URL and the branch (`main`); do not share `.env`.
- Each recipient should create their own `.env` from `.env.example` and enter
  credentials approved for their environment.
- Keep MySQL credentials on the backend host. The Flutter app communicates
  with Laravel and must never connect directly to MySQL.
- Use a separate development database when experimenting with migrations or
  sample data.
- For a company deployment, agree on the production API URL, TLS, CORS (if
  web), authentication, and database account permissions with the backend
  owner before building or distributing the app.
