# Employee Management System

## Project Specification and Development Plan

**Document version:** 1.1\
**Project type:** AI-assisted full-stack development exercise\
**Prepared:** December 2026\
**Status:** Submission-ready specification; implementation status is
stated separately below.

------------------------------------------------------------------------

## 1. Project overview

The Employee Management System is a small full-stack application for
viewing and creating employee records.

**Technology stack**

-   Frontend: Flutter and Dart
-   Backend: PHP 8.3 and Laravel 13
-   Database: MySQL 8.4
-   Communication: REST API using JSON
-   State management: Provider
-   Version control: Git and GitHub

The key business rule is to highlight an employee in green only when the
employee is **active** and has completed **more than five full years**
of service.

## 2. Objectives

1.  Build a Flutter application connected to a Laravel REST API.
2.  Store employee records in MySQL.
3.  Retrieve and display employees.
4.  Apply the highlighting rule consistently.
5.  Support employee creation and, as a planned extension, viewing
    details, editing, and deletion.
6.  Use a specification-driven AI-assisted workflow.
7.  Test the application and understand the generated code.
8.  Submit source code, this specification, and setup instructions.

## 3. Scope

### 3.1 Current implemented scope

-   Retrieve and display all employees.
-   Create an employee through the API and Flutter form.
-   Display active/inactive status.
-   Highlight qualifying employees using the backend-provided
    `is_highlighted` value.
-   Handle loading, empty, API error, and validation states.
-   Store employee data in MySQL.

### 3.2 Planned extensions (not represented as completed)

-   View an individual employee's details.
-   Edit an employee.
-   Delete an employee.
-   Add authentication or role-based permissions if required.

Payroll, attendance, leave management, document uploads, push
notifications, advanced analytics, multi-company support, and production
deployment are outside the initial exercise scope.

## 4. Technology and environment

  Layer              Technology             Purpose
  ------------------ ---------------------- ------------------------------
  Frontend           Flutter / Dart         Application UI
  Backend            PHP 8.3 / Laravel 13   REST API and business logic
  Database           MySQL 8.4              Employee data
  API format         JSON                   Client/server communication
  State management   Provider               Flutter application state
  IDE                Visual Studio Code     Development
  Database client    MySQL Workbench        Optional database inspection
  Version control    Git / GitHub           Source control

### 4.1 Environment configuration

The application is designed to run on a developer's Windows, macOS, or
Linux workstation. Paths, database ports, usernames, and credentials are
environment-specific and must be configured locally.

Example Laravel `.env` settings (use values appropriate to your own
MySQL installation):

``` env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=employee_management
DB_USERNAME=your_database_username
DB_PASSWORD=your_database_password
```

Do not commit `.env` or real credentials. Keep `.env.example` limited to
placeholders.

## 5. Main workflow

1.  The user opens the Flutter application.
2.  Flutter requests employee data from Laravel.
3.  Laravel retrieves employee records from MySQL.
4.  Laravel calculates whether each employee qualifies for highlighting.
5.  Flutter displays the records and applies green styling only when
    `is_highlighted` is `true`.
6.  The user can create an employee.
7.  Flutter refreshes the displayed list after a successful creation.

## 6. Functional requirements

  -----------------------------------------------------------------------
  ID                      Requirement             Expected behaviour
  ----------------------- ----------------------- -----------------------
  FR-01                   List employees          Display records
                                                  returned by the API.

  FR-02                   Create employee         Validate and save a new
                                                  employee.

  FR-03                   Employment status       Display Active or
                                                  Inactive.

  FR-04                   Highlight employee      Apply green styling
                                                  only when both business
                                                  conditions are met.

  FR-05                   Loading state           Show progress while a
                                                  request is running.

  FR-06                   Empty state             Explain when no
                                                  employee records exist.

  FR-07                   Error state             Show a useful message
                                                  when an API request
                                                  fails.

  FR-08                   Validation              Display backend
                                                  validation errors
                                                  clearly.

  FR-09                   Refresh                 Allow employee data to
                                                  be reloaded.
  -----------------------------------------------------------------------

Details, update, and delete requirements may be added when those
endpoints and screens are implemented.

## 7. Employee highlighting rule

An employee is highlighted in green only when both conditions are true:

1.  `status == "active"`.
2.  The employee's five-year anniversary is strictly earlier than
    today's date.

Exactly five completed years does **not** qualify. Compare full calendar
dates, not just year numbers.

Example when the current date is 10 December 2026:

  Joining date       Status     Highlight?
  ------------------ ---------- ------------
  9 December 2021    Active     Yes
  10 December 2021   Active     No
  11 December 2021   Active     No
  1 January 2019     Inactive   No
  1 January 2025     Active     No

Laravel is the source of truth for this calculation and returns
`is_highlighted` as a boolean. Flutter uses that boolean for styling and
does not independently recalculate tenure. The derived value is not
stored as a permanent database column.

## 8. Employee data model

The primary table is `employees`.

  Column                        Type                  Notes
  ----------------------------- --------------------- -------------------------------------
  `id`                          BIGINT UNSIGNED       Primary key, auto-increment
  `employee_code`               VARCHAR(30)           Required and unique
  `name`                        VARCHAR(150)          Required
  `email`                       VARCHAR(255)          Required and unique
  `phone`                       VARCHAR(25)           Optional; validate format
  `department`                  VARCHAR(100)          Required
  `designation`                 VARCHAR(100)          Required
  `date_of_joining`             DATE                  Required; must not be in the future
  `status`                      VARCHAR(20) or ENUM   `active` or `inactive`
  `created_at` / `updated_at`   TIMESTAMP             Laravel timestamps

The backend validates required fields, email format and uniqueness,
phone format when supplied, valid status, and a non-future joining date.
Employee-code generation is handled by the backend implementation.

## 9. Backend architecture

Use Laravel's conventional MVC structure:

``` text
employee_management_backend/
├── app/
│   ├── Http/Controllers/Api/
│   │   └── EmployeeController.php
│   └── Models/
│       └── Employee.php
├── database/
│   ├── migrations/
│   └── seeders/
├── routes/
│   └── api.php
├── .env.example
└── artisan
```

Responsibilities:

-   **Model:** represents employee records and casts date fields.
-   **Migration:** creates the employee table and constraints.
-   **Seeder:** provides repeatable sample data for local demonstration.
-   **Controller:** validates requests, performs employee operations,
    and formats responses.
-   **API routes:** expose the supported endpoints.
-   **Business rule:** calculates `is_highlighted` using status, joining
    date, and the current date.

Keep database access and business logic out of Flutter widgets.

## 10. REST API contract

Local development base URL:

``` text
http://127.0.0.1:8000/api
```

### 10.1 Currently implemented endpoints

  Method   Endpoint       Description
  -------- -------------- ------------------------
  GET      `/employees`   Retrieve all employees
  POST     `/employees`   Create an employee

The current repository implementation supports these two employee
endpoints. The endpoints below are possible future extensions, not
claims about the current implementation.

### 10.2 Planned endpoints

  Method   Endpoint            Planned purpose
  -------- ------------------- -----------------------
  GET      `/employees/{id}`   Retrieve one employee
  PUT      `/employees/{id}`   Update an employee
  DELETE   `/employees/{id}`   Delete an employee

### 10.3 List response example

``` json
{
  "success": true,
  "message": "Employees retrieved successfully.",
  "total": 1,
  "data": [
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
  ]
}
```

This is an illustrative response. The actual highlight value is
calculated at request time.

### 10.4 Create request example

``` json
{
  "name": "Example Employee",
  "email": "employee@example.com",
  "phone": "9876543210",
  "department": "Engineering",
  "designation": "Developer",
  "date_of_joining": "2024-05-12",
  "status": "active"
}
```

The backend generates the employee code. A successful creation should
return HTTP `201`; validation failures should return HTTP `422`.

## 11. Flutter application

The Flutter client communicates with Laravel over HTTP. It must not
connect directly to MySQL.

Suggested separation of responsibilities:

-   **Model:** parses employee JSON.
-   **API service:** sends HTTP requests and parses responses.
-   **Provider:** manages loading, data, and error state.
-   **Screens/widgets:** render the employee list and creation form.

The employee list should show employee name, code, department,
designation, joining date, and status. Qualifying employees receive
green styling based on the API's `is_highlighted` field.

### API base URLs

  -----------------------------------------------------------------------
  Target                              Local development base URL
  ----------------------------------- -----------------------------------
  Android emulator                    `http://10.0.2.2:8000/api/`

  Windows desktop / browser on the    `http://127.0.0.1:8000/api/`
  development computer                

  Physical Android device             Use the development computer's
                                      reachable LAN IP
  -----------------------------------------------------------------------

For a physical device, both devices must be able to communicate over the
network and the Laravel server/firewall must permit the connection. Use
HTTPS for deployed environments.

## 12. AI-assisted development workflow

1.  **Specify:** define requirements, data fields, business rules, API
    contracts, and acceptance criteria.
2.  **Review:** ask the coding agent to identify ambiguity and risks.
3.  **Plan:** request a small implementation plan and a list of files to
    change.
4.  **Implement incrementally:** work on one logical feature at a time.
5.  **Inspect:** review generated code and understand it before
    accepting it.
6.  **Test:** run migrations, seed local data, test APIs, and verify the
    UI.
7.  **Correct:** provide exact failures to the agent and request focused
    fixes.
8.  **Document:** record the AI tool, meaningful prompts, changes, and
    actual test results.

Only record tools and tests that were genuinely used or run.

## 13. Testing and acceptance criteria

-   Employee migration creates the expected table and columns.
-   `GET /api/employees` returns employee records.
-   `POST /api/employees` validates and creates an employee.
-   Invalid data returns useful validation errors.
-   The list screen loads data from the API.
-   Active employees with more than five full years are highlighted
    green.
-   Exactly five years does not qualify.
-   Inactive employees are never highlighted.
-   Loading, empty, error, and validation states are handled.
-   API connection failure does not crash the app.

Test boundary dates using a controlled clock/date where practical.

## 14. Run instructions

### Database

1.  Start the local MySQL Server service.
2.  Create the `employee_management` database if it does not exist.
3.  Configure the backend `.env` with the correct local database
    connection values.

### Laravel backend

From the backend directory:

``` powershell
composer install
Copy-Item .env.example .env
php artisan key:generate
```

If `.env` already exists, do not overwrite it; update its database
settings. Then run:

``` powershell
php artisan config:clear
php artisan migrate
php artisan db:seed --class=EmployeeSeeder
php artisan serve
```

Run the seeder only when appropriate for a development database. Do not
seed a company or production database without approval.

### Flutter frontend

From the Flutter directory:

``` powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

Choose the API base URL appropriate to the target platform.

## 15. Security and quality

-   Never commit `.env`, database passwords, API secrets, or access
    tokens.
-   Keep `.env.example` populated with placeholders only.
-   Validate all incoming data on the backend.
-   Use Laravel's ORM/query builder.
-   Calculate `is_highlighted` on the backend; do not trust a
    client-supplied value.
-   Do not expose stack traces or credentials in API responses.
-   Keep dependencies minimal and code maintainable.
-   Use meaningful Git commits.
-   Use HTTPS and appropriate authentication/authorization before
    production deployment.

## 16. Submission structure

``` text
Employee_Management/
├── employee_management_backend/
├── employee_management_flutter/
├── docs/
│   ├── PROJECT_SPECIFICATION.md
│   └── SETUP_AND_HANDOVER_GUIDE.md
└── README.md
```

Do not include dependency folders, local secrets, or machine-specific
build outputs unless explicitly required.

## 17. Definition of done

The current implementation is ready for demonstration when:

-   Laravel connects to MySQL.
-   The employee table and sample records are available in the
    development database.
-   The implemented list and create API operations work.
-   Flutter retrieves and displays employees.
-   The backend calculates the highlight flag correctly.
-   Flutter uses the flag to apply green styling.
-   Loading, empty, error, and validation states are handled.
-   The source code and setup documentation are included in the
    submission.
-   The developer can explain the architecture, business rule, API flow,
    and AI-assisted changes.

**Implementation note:** The current repository's implemented employee
API operations are GET and POST. Do not describe employee details,
update, or delete as completed until those features are actually
implemented and tested.
