class Employee {
  const Employee({
    required this.id,
    required this.employeeCode,
    required this.name,
    required this.email,
    required this.phone,
    required this.department,
    required this.designation,
    required this.dateOfJoining,
    required this.status,
    required this.isHighlighted,
  });

  final int id;
  final String employeeCode;
  final String name;
  final String email;
  final String? phone;
  final String department;
  final String designation;
  final String dateOfJoining;
  final String status;
  final bool isHighlighted;

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] as int,
      employeeCode: json['employee_code'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      department: json['department'] as String,
      designation: json['designation'] as String,
      dateOfJoining: json['date_of_joining'] as String,
      status: json['status'] as String,
      isHighlighted: json['is_highlighted'] as bool,
    );
  }
}
