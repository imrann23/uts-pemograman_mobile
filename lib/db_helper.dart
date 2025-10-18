import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'employee.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'payroll.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE employees (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            position TEXT NOT NULL,
            baseSalary REAL NOT NULL,
            allowance REAL NOT NULL,
            deduction REAL NOT NULL,
            totalSalary REAL NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertEmployee(Employee e) async {
    final database = await db;
    e.totalSalary = e.baseSalary + e.allowance - e.deduction;
    return await database.insert('employees', e.toMap());
  }

  Future<List<Employee>> getEmployees() async {
    final database = await db;
    final List<Map<String, dynamic>> maps = await database.query('employees', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => Employee.fromMap(maps[i]));
  }

  Future<int> updateEmployee(Employee e) async {
    final database = await db;
    e.totalSalary = e.baseSalary + e.allowance - e.deduction;
    return await database.update('employees', e.toMap(), where: 'id = ?', whereArgs: [e.id]);
  }

  Future<int> deleteEmployee(int id) async {
    final database = await db;
    return await database.delete('employees', where: 'id = ?', whereArgs: [id]);
  }
}
