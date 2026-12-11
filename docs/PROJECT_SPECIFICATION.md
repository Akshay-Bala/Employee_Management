# Employee Management System

## Project Specification and Development Plan

**Document version:** 1.0\
**Project type:** AI-native full-stack development exercise\
**Prepared on:** 10 December 2026\
**Status:** Initial specification

------------------------------------------------------------------------

## 1. Project Overview

The Employee Management System is a small full-stack application that
allows a user to view and manage employee records.

**Technology stack** - Frontend: Flutter and Dart - Backend: PHP 8.3 and
Laravel 13 - Database: MySQL 8.4 - Communication: REST API using JSON -
AI coding agent: OpenAI Codex, Claude Code, Cursor, or an equivalent
tool

The key business requirement is to highlight employees in green only
when they are active and have completed **more than five full years**
with the organization.

The application should remain small enough for a two-day exercise. The
objective is a working, understandable full-stack application, not a
complete HR platform.

## 2. Project Objectives

1.  Build a Flutter application connected to a Laravel REST API.
2.  Store employee records in MySQL.
3.  Display all employees.
4.  Apply the employee highlighting rule consistently.
5.  Support basic employee create, read, update, and delete (CRUD)
    operations.
6.  Use a specification-driven AI-assisted development workflow.
7.  Test the application and understand the AI-assisted code.
8.  Submit source code, the specification, and clear run instructions.

## 3. Scope

### 3.1 In scope

-   Display all employees.
-   View an individual employee's details.
-   Add, edit, and delete employees.
-   Store employee information in MySQL.
-   Retrieve and modify records through Laravel REST APIs.
-   Display active/inactive employment status.
-   Highlight qualifying employees in green.
-   Handle loading, empty, validation, and API error states.
-   Include sample employee data for demonstration.
-   Document setup, execution, API endpoints, and AI-assisted
    development.

### 3.2 Out of scope for the initial exercise

Unless specifically requested by the evaluator or time remains, the
initial version will not include: - User login, authentication, or
role-based permissions. - Payroll, attendance, leave, or performance
management. - Employee document uploads. - Push notifications. -
Advanced reports and analytics. - Multi-company support. - Cloud
deployment or production infrastructure.

Keeping these features out of scope helps complete and test the required
application within two days.

## 4. Technology Stack and Current Environment

  -----------------------------------------------------------------------
  Layer                   Technology              Purpose
  ----------------------- ----------------------- -----------------------
  Frontend                Flutter / Dart          Mobile application UI

  Backend                 PHP 8.3 / Laravel 13    REST API and business
                                                  logic

  Database                MySQL 8.4               Employee data storage

  API format              JSON                    Frontend/backend
                                                  communication

  API testing             Postman or equivalent   Endpoint verification

  IDE                     Visual Studio Code      Development

  Database client         MySQL Workbench         Database inspection

  AI coding agent         Codex / Claude Code /   Specification-led
                          Cursor                  implementation

  Version control         Git                     Source control
  -----------------------------------------------------------------------

### 4.1 Local environment already configured

-   Operating system: Windows.
-   PHP 8.3 installed.
-   Composer installed.
-   Laravel project created.
-   Laravel version: 13.46.0.
-   MySQL Server 8.4.9 installed and running.
-   MySQL Workbench connection configured.
-   MySQL host: `127.0.0.1`.
-   MySQL port: `3307`.
-   Database created: `employee_management`.
-   Laravel default migrations have run successfully.

Backend project directory:

``` text
C:\Users\aksha\Desktop\Zylu Task\employee_management_backend
```

Database configuration in the backend `.env` file (keep the actual
password private):

``` env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3307
DB_DATABASE=employee_management
DB_USERNAME=root
DB_PASSWORD=YOUR_LOCAL_MYSQL_PASSWORD
```

Do not commit `.env` or real credentials to source control. Provide an
`.env.example` with placeholder values.

## 5. Main User Workflow

The initial application is a simple employee administration interface.
Authentication is not included in the initial scope.

1.  The user opens the Flutter application.
2.  Flutter requests the employee list from Laravel.
3.  Laravel retrieves employee records from MySQL.
4.  Laravel calculates whether each employee meets the highlighting
    rule.
5.  Flutter displays the employee list and applies green styling to
    qualifying employees.
6.  The user can open an employee record to view its details.
7.  The user can add, edit, or delete employee records.
8.  Flutter refreshes the displayed data after a successful operation.

## 6. Functional Requirements

  -----------------------------------------------------------------------
  ID                      Requirement             Expected behaviour
  ----------------------- ----------------------- -----------------------
  FR-01                   List employees          Display all employee
                                                  records returned by the
                                                  API.

  FR-02                   View employee           Display the complete
                                                  details of a selected
                                                  employee.

  FR-03                   Add employee            Validate and save a new
                                                  employee record.

  FR-04                   Edit employee           Update an existing
                                                  employee record.

  FR-05                   Delete employee         Delete a selected
                                                  employee after
                                                  confirmation.

  FR-06                   Employment status       Display whether an
                                                  employee is Active or
                                                  Inactive.

  FR-07                   Highlight qualifying    Use green styling only
                          employee                when both business
                                                  conditions are met.

  FR-08                   Loading state           Show a loading
                                                  indicator while an API
                                                  request is in progress.

  FR-09                   Empty state             Show a clear message
                                                  when no employee
                                                  records exist.

  FR-10                   Error state             Show a useful message
                                                  when an API request
                                                  fails.

  FR-11                   Refresh list            Allow the user to
                                                  reload employee
                                                  records.
  -----------------------------------------------------------------------

## 7. Employee Highlighting Business Rule

An employee must be highlighted in green only when **both** conditions
are true:

1.  Employment status is `active`.
2.  The employee has completed **more than five full years** from their
    joining date as of the current date.

Logical rule:

``` text
is_highlighted =
    status == "active"
    AND date_of_joining is earlier than (today minus 5 calendar years)
```

Compare complete dates, not just year numbers.

### 7.1 Boundary conditions

  Employee condition                         Highlight?
  ------------------------------------------ -----------------------
  Active, completed more than five years     Yes --- green
  Active, exactly five years                 No --- normal styling
  Active, less than five years               No --- normal styling
  Inactive, completed more than five years   No --- normal styling
  Inactive, exactly five years               No --- normal styling
  Inactive, less than five years             No --- normal styling

Example if the current date is 10 December 2026:

-   Joining on 9 December 2021: more than five full years; qualifies if
    active.
-   Joining on 10 December 2021: exactly five years; does not qualify.
-   Joining on 11 December 2021: less than five years; does not qualify.

The comparison should be date-based and handle leap years correctly.

### 7.2 Location of business logic

Laravel should be the source of truth for the highlighting calculation.
The employee list API should return an `is_highlighted` boolean for each
employee.

Flutter should use this field to apply green styling. It should not
independently implement a different version of the rule.

`is_highlighted` is derived from status, joining date, and the current
date. It does not need to be stored as a permanent database column.

## 8. Employee Data Model

The primary business table is `employees`.

### 8.1 Proposed columns

  -----------------------------------------------------------------------
  Column                  Type                    Constraints / notes
  ----------------------- ----------------------- -----------------------
  `id`                    BIGINT UNSIGNED         Primary key,
                                                  auto-increment

  `employee_code`         VARCHAR(30)             Required, unique;
                                                  generated by Laravel

  `name`                  VARCHAR(150)            Required

  `email`                 VARCHAR(255)            Required, unique

  `phone`                 VARCHAR(25)             Optional; exactly 10
                                                  digits when provided

  `department`            VARCHAR(100)            Required

  `designation`           VARCHAR(100)            Required

  `date_of_joining`       DATE                    Required; must not be
                                                  in the future

  `status`                VARCHAR(20) or ENUM     `active` or `inactive`;
                                                  default `active`

  `created_at`            TIMESTAMP               Laravel timestamp

  `updated_at`            TIMESTAMP               Laravel timestamp
  -----------------------------------------------------------------------

Use Laravel migration conventions. A string with validation may be
preferred over a database-specific ENUM if portability is important.

### 8.2 Validation

The backend generates employee codes after inserting a record, using the
auto-incrementing ID (for example, `EMP001`). Clients must not provide the
code. The backend validates that the generated code is unique. It also
validates: - Name is present and within the maximum length. - Email is
valid and unique. - Phone is optional and contains exactly 10 digits when
provided. - Department and designation are present. - Date of joining is
valid and is not in the future. - Status is either `active` or `inactive`.

For updates, unique validation must ignore the current employee's own
record.

## 9. Backend Architecture

Use Laravel's conventional MVC structure and keep responsibilities
separated.

``` text
employee_management_backend/
├── app/
│   ├── Http/
│   │   └── Controllers/
│   │       └── Api/
│   │           └── EmployeeController.php
│   └── Models/
│       └── Employee.php
├── database/
│   ├── migrations/
│   │   └── create_employees_table.php
│   └── seeders/
│       ├── DatabaseSeeder.php
│       └── EmployeeSeeder.php
├── routes/
│   └── api.php
├── .env
└── artisan
```

The exact structure may be adjusted to follow Laravel 13 project
conventions.

### 9.1 Responsibilities

-   **Employee model:** Represents employee records and defines fillable
    fields and casts.
-   **Migration:** Creates the `employees` table.
-   **Seeder:** Inserts realistic sample records.
-   **Employee controller:** Handles API requests, validation, CRUD
    operations, and response formatting.
-   **API routes:** Expose employee endpoints.
-   **Business rule:** Calculates `is_highlighted` using the current
    date and employee status. Keep the calculation reusable and
    testable.

Avoid placing database logic or complex business rules in Flutter
widgets.

## 10. REST API Specification

Local development base URL:

``` text
http://127.0.0.1:8000/api
```

### 10.1 Endpoint summary

  Method   Endpoint            Description
  -------- ------------------- ------------------------
  GET      `/employees`        Retrieve all employees
  GET      `/employees/{id}`   Retrieve one employee
  POST     `/employees`        Create an employee
  PUT      `/employees/{id}`   Update an employee
  DELETE   `/employees/{id}`   Delete an employee

### 10.2 List employees

Request:

``` http
GET /api/employees
Accept: application/json
```

Illustrative response:

``` json
{
  "success": true,
  "message": "Employees retrieved successfully",
  "data": [
    {
      "id": 1,
      "employee_code": "EMP001",
      "name": "Rahul Kumar",
      "email": "rahul@example.com",
      "phone": "9876543210",
      "department": "IT",
      "designation": "Software Developer",
      "date_of_joining": "2019-01-10",
      "status": "active",
      "is_highlighted": true
    }
  ]
}
```

The example is illustrative. The actual `is_highlighted` value must be
calculated from the current date and stored employee values.

### 10.3 Retrieve one employee

``` http
GET /api/employees/1
Accept: application/json
```

Return the selected employee, including the derived highlighting value.
Return HTTP `404` if the record does not exist.

### 10.4 Create an employee

``` http
POST /api/employees
Content-Type: application/json
Accept: application/json
```

Example request body:

``` json
{
  "name": "Anjali Nair",
  "email": "anjali@example.com",
  "phone": "9876501234",
  "department": "Human Resources",
  "designation": "HR Executive",
  "date_of_joining": "2024-05-12",
  "status": "active"
}
```

Return the created employee. Use HTTP `201` for successful creation and
HTTP `422` for validation errors. The response includes the generated
employee code.

### 10.5 Update an employee

``` http
PUT /api/employees/1
Content-Type: application/json
Accept: application/json
```

Accept validated employee fields and return the updated employee.
Recalculate `is_highlighted` after the update.

### 10.6 Delete an employee

``` http
DELETE /api/employees/1
Accept: application/json
```

Return a clear success response. Return HTTP `404` if the employee does
not exist.

### 10.7 Response conventions

-   `200`: Successful retrieval or update.
-   `201`: Successful creation.
-   `204` or `200`: Successful deletion, depending on the chosen
    response convention.
-   `404`: Employee not found.
-   `422`: Validation failure.
-   `500`: Unexpected server error.

Do not expose stack traces, database credentials, or sensitive internal
details in API responses.

## 11. Flutter Application Specification

### 11.1 Screen 1 --- Employee List

The main screen should: - Fetch and display all employees from the
API. - Show employee name, code, department, designation, joining date,
and status. - Apply green background, border, or another clear green
visual treatment when `is_highlighted` is `true`. - Display an
Active/Inactive status label. - Provide navigation to employee
details. - Provide an Add Employee action. - Support pull-to-refresh or
an equivalent refresh action. - Display loading, empty, and error
states.

### 11.2 Screen 2 --- Employee Details

Display: - Employee code. - Full name. - Email and phone. - Department
and designation. - Date of joining. - Employment status. - Whether the
employee qualifies for highlighting.

Provide Edit and Delete actions.

### 11.3 Screen 3 --- Add Employee

Provide a form for: - Full name. - Email. - Phone. - Department. -
Designation. - Date of joining. - Employment status. Show the generated
employee code after the record is created.

Validate required fields and show backend validation errors clearly.

### 11.4 Screen 4 --- Edit Employee

Reuse the employee form with existing values populated. Submit changes
to the update endpoint.

### 11.5 Suggested Flutter structure

``` text
employee_management_flutter/
└── lib/
    ├── main.dart
    ├── models/
    │   └── employee_model.dart
    ├── services/
    │   └── employee_service.dart
    ├── providers/
    │   └── employee_provider.dart
    ├── screens/
    │   ├── employee_list_screen.dart
    │   ├── employee_details_screen.dart
    │   └── employee_form_screen.dart
    ├── widgets/
    │   └── employee_card.dart
    └── utils/
        └── app_constants.dart
```

This is a suggested structure, not a requirement to create every file
before implementation.

### 11.6 State management and API communication

Provider is a suitable state-management choice for this small exercise.
Keep HTTP requests in a service class and UI state in a provider.

The frontend should: - Parse API JSON into an `Employee` model. - Use a
configurable API base URL. - Handle loading and error states. - Refresh
the list after create, update, and delete. - Use the backend's
`is_highlighted` value to style employee cards.

### 11.7 Local API base URL

For an Android emulator:

``` text
http://10.0.2.2:8000/api
```

For a Flutter Windows desktop application:

``` text
http://127.0.0.1:8000/api
```

For a physical Android device, use the computer's LAN IP address and
ensure both devices can communicate over the network.

The Laravel development server must listen on an address reachable by
the selected device. `127.0.0.1` on a phone refers to the phone itself,
not the development computer.

## 12. AI-Native, Specification-Driven Development

AI assistance is a required part of this exercise. Use this
specification as the source of truth throughout implementation.

### 12.1 Workflow

1.  **Specify:** Define requirements, data fields, business rules, API
    contracts, and acceptance criteria before coding.
2.  **Review:** Ask the AI coding agent to identify ambiguity, missing
    cases, and risks.
3.  **Plan:** Ask the agent for a small implementation plan and the
    files it intends to create or modify.
4.  **Implement incrementally:** Generate one logical part at a time,
    such as migration, model, controller, API, Flutter model, or screen.
5.  **Inspect:** Review generated code and understand its purpose before
    accepting it.
6.  **Test:** Run migrations, seed data, test API endpoints, and verify
    the UI.
7.  **Correct:** Give the agent specific test failures and request
    focused fixes.
8.  **Document:** Record the AI tool, meaningful prompts, generated
    changes, human review, and test evidence.

### 12.2 Example AI implementation prompt

``` text
Read docs/PROJECT_SPECIFICATION.md before making changes.

We are implementing the Employee Management System
using Laravel 13, PHP 8.3 and MySQL.

Implement only the Employee model and its migration
according to the specification.

Requirements:
- Follow Laravel conventions.
- Include all specified employee fields.
- Add appropriate database constraints and indexes.
- Ensure date_of_joining is stored as a date.
- Do not add unrelated features or dependencies.
- Do not modify unrelated files.
- Explain each file created or changed.
- Identify assumptions before implementing them.

After implementation, provide commands to run the migration
and a short checklist to verify the result.
```

### 12.3 AI development log

Maintain `docs/AI_DEVELOPMENT_LOG.md`:

  ----------------------------------------------------------------------------
  Date           AI tool        Task / prompt    Files affected Human review
                                summary                         and test
                                                                result
  -------------- -------------- ---------------- -------------- --------------
  To be          Actual tool    Specification    To be          To be
  completed      used           review           completed      completed

  To be          Actual tool    Laravel          To be          To be
  completed      used           implementation   completed      completed

  To be          Actual tool    Flutter          To be          To be
  completed      used           implementation   completed      completed

  To be          Actual tool    Debugging and    To be          To be
  completed      used           refinements      completed      completed
  ----------------------------------------------------------------------------

Only record tools and work that were actually used. Do not claim
generated code was tested unless tests were run.

## 13. Testing and Acceptance Criteria

### 13.1 Business-rule test cases

Assume the current date for this test is 10 December 2026.

  Test   Joining date       Status     Expected highlighting
  ------ ------------------ ---------- -----------------------
  1      9 December 2021    Active     Green
  2      10 December 2021   Active     Normal
  3      11 December 2021   Active     Normal
  4      1 January 2019     Inactive   Normal
  5      1 January 2025     Active     Normal

The application should use the actual current date at runtime. Tests
should use a controlled date or testable date provider so boundary cases
can be verified reliably.

### 13.2 Backend tests

-   Employee migration creates the expected table and columns.
-   Employee list endpoint returns records.
-   Employee details endpoint returns the correct record.
-   Unknown employee ID returns `404`.
-   Valid employee can be created.
-   Invalid employee data returns validation errors.
-   Duplicate employee code and email are rejected.
-   Existing employee can be updated.
-   Employee can be deleted.
-   Highlighting logic passes all boundary cases.

### 13.3 Flutter tests and manual checks

-   Employee list loads from the API.
-   Qualifying employees are green.
-   Non-qualifying employees are not green.
-   Employee details screen shows correct data.
-   Add and edit forms validate inputs.
-   Successful changes refresh the employee list.
-   Delete action asks for confirmation.
-   Loading, empty, and error states are visible.
-   API connection failure does not crash the application.

## 14. Development and Run Instructions

These instructions will be refined after implementation. The local
environment currently uses the backend directory and MySQL port
described in Section 4.1.

### 14.1 Database

1.  Start the MySQL 8.4 Windows service.
2.  Connect using MySQL Workbench or the MySQL CLI.
3.  Confirm that `employee_management` exists.
4.  Configure the backend `.env` file with local database credentials.

### 14.2 Laravel backend

Open PowerShell in the backend project directory:

``` powershell
cd "C:\Users\aksha\Desktop\Zylu Task\employee_management_backend"
```

Configure `.env`, then run:

``` powershell
php artisan config:clear
php artisan migrate
php artisan db:seed
php artisan serve
```

The local development server normally runs at:

``` text
http://127.0.0.1:8000
```

Run `php artisan db:seed` after the employee seeder has been
implemented. Avoid repeatedly seeding duplicate records unless the
seeder is designed to be repeatable.

### 14.3 Flutter frontend

After the Flutter project has been created:

``` powershell
cd path\to\employee_management_flutter
flutter pub get
flutter run
```

Set the API base URL appropriate to the target platform before running
the application.

## 15. Security and Quality Considerations

-   Never commit `.env`, database passwords, or API secrets.
-   Validate all incoming data on the backend.
-   Use Laravel's ORM/query builder for database operations.
-   Do not trust client-provided `is_highlighted`; calculate it on the
    backend.
-   Avoid exposing internal exceptions or credentials in API responses.
-   Keep dependencies to a minimum.
-   Use clear names and small, maintainable methods.
-   Keep the specification and implementation aligned.
-   Use Git commits to preserve meaningful development milestones.

## 16. Final Submission Structure

``` text
Employee_Management/
├── employee_management_backend/
├── employee_management_flutter/
├── docs/
│   ├── PROJECT_SPECIFICATION.md
│   ├── API_DOCUMENTATION.md
│   └── AI_DEVELOPMENT_LOG.md
└── README.md
```

The source code folders should include files required to rebuild and run
each application. Do not include generated dependency folders, local
secrets, or machine-specific build outputs unless explicitly required by
the submission instructions.

## 17. Two-Day Implementation Plan

### Day 1 --- Specification and Laravel backend

  -----------------------------------------------------------------------
  Activity                            Target
  ----------------------------------- -----------------------------------
  Review and finalize specification   Requirements and acceptance
                                      criteria agreed

  Create employee migration and model Employee schema ready

  Create seeder and sample data       Demonstration records available

  Implement REST APIs                 CRUD endpoints available

  Implement and test highlighting     Boundary cases pass
  rule                                

  Test APIs                           Requests and responses verified

  Start Flutter project and basic     Frontend foundation ready
  list UI                             
  -----------------------------------------------------------------------

### Day 2 --- Flutter integration and submission

  Activity                               Target
  -------------------------------------- ------------------------------------
  Create Flutter model and API service   API communication ready
  Implement employee list                Employees displayed
  Implement details and form screens     CRUD UI available
  Apply green highlighting               Business rule visible in UI
  Test full-stack workflow               CRUD and edge cases verified
  Fix bugs and polish UI                 Stable demonstration
  Complete README and AI log             Submission documentation ready
  Final review                           Source code and instructions ready

## 18. Definition of Done

The exercise is complete when:

-   Laravel backend runs successfully.
-   MySQL stores employee records.
-   Required REST endpoints work.
-   Flutter fetches and displays employee records from Laravel.
-   Active employees who have completed more than five full years are
    highlighted in green.
-   Exactly five years does not qualify.
-   Inactive employees are not highlighted, regardless of tenure.
-   Basic employee CRUD operations work.
-   Loading, empty, and error states are handled.
-   Source code, specification, AI development log, API documentation,
    and run instructions are submitted.
-   The developer can explain the architecture, business rule, API flow,
    and AI-generated code.

------------------------------------------------------------------------

**End of specification**

This document is the initial implementation baseline. If a requirement
changes, update this specification and the related tests before or
alongside changing the code.
