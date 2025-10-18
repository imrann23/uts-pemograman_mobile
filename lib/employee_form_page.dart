import 'package:flutter/material.dart';
import 'employee.dart';
import 'db_helper.dart';

class EmployeeFormPage extends StatefulWidget {
  final Employee? employee;
  const EmployeeFormPage({super.key, this.employee});

  @override
  State<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends State<EmployeeFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _positionCtrl = TextEditingController();
  final _baseCtrl = TextEditingController();
  final _allowanceCtrl = TextEditingController();
  final _deductionCtrl = TextEditingController();

  final DBHelper _db = DBHelper();

  @override
  void initState() {
    super.initState();
    if (widget.employee != null) {
      _nameCtrl.text = widget.employee!.name;
      _positionCtrl.text = widget.employee!.position;
      _baseCtrl.text = widget.employee!.baseSalary.toString();
      _allowanceCtrl.text = widget.employee!.allowance.toString();
      _deductionCtrl.text = widget.employee!.deduction.toString();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _positionCtrl.dispose();
    _baseCtrl.dispose();
    _allowanceCtrl.dispose();
    _deductionCtrl.dispose();
    super.dispose();
  }

  double _computeTotal() {
    final base = double.tryParse(_baseCtrl.text) ?? 0;
    final allow = double.tryParse(_allowanceCtrl.text) ?? 0;
    final ded = double.tryParse(_deductionCtrl.text) ?? 0;
    return base + allow - ded;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final emp = Employee(
      id: widget.employee?.id,
      name: _nameCtrl.text,
      position: _positionCtrl.text,
      baseSalary: double.parse(_baseCtrl.text),
      allowance: double.parse(_allowanceCtrl.text),
      deduction: double.parse(_deductionCtrl.text),
    );
    if (widget.employee == null) {
      await _db.insertEmployee(emp);
    } else {
      await _db.updateEmployee(emp);
    }
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final total = _computeTotal();
    return Scaffold(
      appBar: AppBar(title: Text(widget.employee == null ? 'Tambah Karyawan' : 'Edit Karyawan')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Karyawan'),
                validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _positionCtrl,
                decoration: const InputDecoration(labelText: 'Jabatan'),
                validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _baseCtrl,
                decoration: const InputDecoration(labelText: 'Gaji Pokok'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                onChanged: (_) => setState(() {}),
              ),
              TextFormField(
                controller: _allowanceCtrl,
                decoration: const InputDecoration(labelText: 'Tunjangan'),
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
              ),
              TextFormField(
                controller: _deductionCtrl,
                decoration: const InputDecoration(labelText: 'Potongan'),
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Text('Total Gaji: \$${total.toStringAsFixed(0)}'),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _save, child: const Text('Simpan')),
            ],
          ),
        ),
      ),
    );
  }
}
