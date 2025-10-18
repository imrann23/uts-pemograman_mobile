import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'employee.dart';
import 'employee_form_page.dart';
import 'employee_detail_page.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DBHelper _db = DBHelper();
  List<Employee> _employees = [];

  final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await _db.getEmployees();
    setState(() {
      _employees = list;
    });
  }

  Future<void> _delete(int id) async {
    await _db.deleteEmployee(id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistem Penggajian Mobile'),
      ),
      body: _employees.isEmpty
          ? const Center(child: Text('Belum ada data karyawan.'))
          : ListView.builder(
              itemCount: _employees.length,
              itemBuilder: (context, index) {
                final e = _employees[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(e.name),
                    subtitle: Text('${e.position} • ${currency.format(e.totalSalary)}'),
                    trailing: PopupMenuButton(
                      onSelected: (value) async {
                        if (value == 'edit') {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => EmployeeFormPage(employee: e)));
                          await _load();
                        } else if (value == 'delete') {
                          final ok = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                    title: const Text('Konfirmasi'),
                                    content: const Text('Hapus data karyawan?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
                                    ],
                                  ));
                          if (ok == true) {
                            await _delete(e.id!);
                          }
                        } else if (value == 'detail') {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => EmployeeDetailPage(employee: e)));
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'detail', child: Text('Detail')),
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const EmployeeFormPage()));
          await _load();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
