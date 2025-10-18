import 'package:flutter/material.dart';
import 'employee.dart';
import 'package:intl/intl.dart';

class EmployeeDetailPage extends StatelessWidget {
  final Employee employee;
  EmployeeDetailPage({super.key, required this.employee});

  final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rincian Gaji'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama: ${employee.name}', style: const TextStyle(fontSize: 18)),
            Text('Jabatan: ${employee.position}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            Text('Gaji Pokok: ${currency.format(employee.baseSalary)}'),
            Text('Tunjangan: ${currency.format(employee.allowance)}'),
            Text('Potongan: ${currency.format(employee.deduction)}'),
            const Divider(height: 24),
            Text('Total Gaji: ${currency.format(employee.totalSalary)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
