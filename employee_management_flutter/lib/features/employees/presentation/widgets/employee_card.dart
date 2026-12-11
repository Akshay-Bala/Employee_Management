import 'package:flutter/material.dart';

import '../../domain/employee.dart';

class EmployeeCard extends StatelessWidget {
  const EmployeeCard({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final highlightColor = employee.isHighlighted
        ? const Color(0xFF2E7D32)
        : const Color(0xFF315C83);
    final secondaryColor = employee.isHighlighted
        ? const Color(0xFF2E7D32)
        : const Color(0xFF627386);

    return Card(
      key: ValueKey('employee-${employee.id}'),
      color: employee.isHighlighted
          ? const Color(0xFFEAF6EC)
          : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: employee.isHighlighted
              ? const Color(0xFF9CCC9F)
              : const Color(0xFFE3E8ED),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: employee.isHighlighted
                      ? const Color(0xFFD4EBD7)
                      : const Color(0xFFE8EEF4),
                  foregroundColor: highlightColor,
                  child: Text(
                    employee.name.isEmpty
                        ? '?'
                        : employee.name[0].toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF17324D),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${employee.designation} · ${employee.department}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF627386)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _StatusLabel(status: employee.status),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.email_outlined,
                  size: 17,
                  color: Color(0xFF8290A0),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    employee.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF46586A)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _EmployeeDetail(
                  icon: Icons.badge_outlined,
                  text: employee.employeeCode,
                  color: secondaryColor,
                ),
                _EmployeeDetail(
                  icon: Icons.calendar_today_outlined,
                  text: 'Joined ${employee.dateOfJoining}',
                  color: secondaryColor,
                ),
                if (employee.phone != null && employee.phone!.isNotEmpty)
                  _EmployeeDetail(
                    icon: Icons.phone_outlined,
                    text: employee.phone!,
                    color: secondaryColor,
                  ),
              ],
            ),
            if (employee.isHighlighted) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.verified_outlined,
                    size: 17,
                    color: highlightColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Active · More than 5 years of service',
                    style: TextStyle(
                      color: highlightColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F3F6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(
          color: Color(0xFF526477),
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _EmployeeDetail extends StatelessWidget {
  const _EmployeeDetail({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF8290A0)),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
}
