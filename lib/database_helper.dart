import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'models/member.dart';
import 'models/fee.dart';
import 'models/attendance.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'gym_management.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE members ADD COLUMN profile_image TEXT');
      await db.execute(
        'ALTER TABLE members ADD COLUMN emergency_contact TEXT DEFAULT ""',
      );
      await db.execute('ALTER TABLE members ADD COLUMN last_visit TEXT');
      await db.execute('ALTER TABLE fees ADD COLUMN payment_method TEXT');
      await db.execute('ALTER TABLE fees ADD COLUMN description TEXT');
      await db.execute('ALTER TABLE fees ADD COLUMN discount REAL DEFAULT 0');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE members(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT NOT NULL,
        membership_plan TEXT NOT NULL,
        join_date TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'Active',
        profile_image TEXT,
        emergency_contact TEXT NOT NULL,
        last_visit TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE fees(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        due_date TEXT NOT NULL,
        payment_date TEXT,
        status TEXT NOT NULL DEFAULT 'Pending',
        payment_method TEXT,
        description TEXT,
        discount REAL DEFAULT 0,
        FOREIGN KEY (member_id) REFERENCES members (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE attendance(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id INTEGER NOT NULL,
        check_in_time TEXT NOT NULL,
        check_out_time TEXT,
        notes TEXT,
        FOREIGN KEY (member_id) REFERENCES members (id)
      )
    ''');
  }

  // Member operations
  Future<int> insertMember(Member member) async {
    final db = await database;
    return await db.insert('members', member.toMap());
  }

  Future<List<Member>> getMembers() async {
    final db = await database;
    final maps = await db.query('members', orderBy: 'name ASC');
    return maps.map((map) => Member.fromMap(map)).toList();
  }

  Future<Member?> getMember(int id) async {
    final db = await database;
    final result = await db.query('members', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? Member.fromMap(result.first) : null;
  }

  Future<int> updateMember(Member member) async {
    final db = await database;
    return await db.update(
      'members',
      member.toMap(),
      where: 'id = ?',
      whereArgs: [member.id],
    );
  }

  Future<int> deleteMember(int id) async {
    final db = await database;
    await db.delete('fees', where: 'member_id = ?', whereArgs: [id]);
    await db.delete('attendance', where: 'member_id = ?', whereArgs: [id]);
    return await db.delete('members', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Member>> searchMembers(String query) async {
    final db = await database;
    final maps = await db.query(
      'members',
      where: 'name LIKE ? OR email LIKE ? OR phone LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return maps.map((map) => Member.fromMap(map)).toList();
  }

  // Fee operations
  Future<int> insertFee(Fee fee) async {
    final db = await database;
    return await db.insert('fees', fee.toMap());
  }

  Future<List<Map<String, dynamic>>> getFeesWithMemberNames() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT f.*, m.name as member_name 
      FROM fees f 
      JOIN members m ON f.member_id = m.id 
      ORDER BY f.due_date DESC
    ''');
  }

  Future<List<Fee>> getMemberFees(int memberId) async {
    final db = await database;
    final maps = await db.query(
      'fees',
      where: 'member_id = ?',
      whereArgs: [memberId],
      orderBy: 'due_date DESC',
    );
    return maps.map((map) => Fee.fromMap(map)).toList();
  }

  Future<int> updateFee(Fee fee) async {
    final db = await database;
    return await db.update(
      'fees',
      fee.toMap(),
      where: 'id = ?',
      whereArgs: [fee.id],
    );
  }

  Future<int> deleteFee(int id) async {
    final db = await database;
    return await db.delete('fees', where: 'id = ?', whereArgs: [id]);
  }

  // Attendance operations
  Future<int> insertAttendance(Attendance attendance) async {
    final db = await database;
    return await db.insert('attendance', attendance.toMap());
  }

  Future<List<Map<String, dynamic>>> getAttendanceWithMemberNames() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT a.*, m.name as member_name 
      FROM attendance a 
      JOIN members m ON a.member_id = m.id 
      ORDER BY a.check_in_time DESC
    ''');
  }

  Future<List<Attendance>> getMemberAttendance(int memberId) async {
    final db = await database;
    final maps = await db.query(
      'attendance',
      where: 'member_id = ?',
      whereArgs: [memberId],
      orderBy: 'check_in_time DESC',
    );
    return maps.map((map) => Attendance.fromMap(map)).toList();
  }

  Future<int> updateAttendance(Attendance attendance) async {
    final db = await database;
    return await db.update(
      'attendance',
      attendance.toMap(),
      where: 'id = ?',
      whereArgs: [attendance.id],
    );
  }

  Future<int> deleteAttendance(int id) async {
    final db = await database;
    return await db.delete('attendance', where: 'id = ?', whereArgs: [id]);
  }

  // Statistics
  Future<int> getTotalMembers() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM members WHERE status = "Active"',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<double> getTotalRevenue() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount - COALESCE(discount, 0)) as total FROM fees WHERE status = "Paid"',
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getPendingFees() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount - COALESCE(discount, 0)) as total FROM fees WHERE status = "Pending"',
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<int> getTodayAttendance() async {
    final db = await database;
    final today = DateTime.now().toIso8601String().split('T')[0];
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM attendance WHERE date(check_in_time) = ?',
      [today],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<Fee>> getOverdueFees() async {
    final db = await database;
    final today = DateTime.now().toIso8601String();
    final maps = await db.query(
      'fees',
      where: 'status = "Pending" AND due_date < ?',
      whereArgs: [today],
      orderBy: 'due_date ASC',
    );
    return maps.map((map) => Fee.fromMap(map)).toList();
  }
}
