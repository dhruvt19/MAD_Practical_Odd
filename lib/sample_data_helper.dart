import 'database_helper.dart';
import 'models/member.dart';
import 'models/fee.dart';
import 'models/attendance.dart';

class SampleDataHelper {
  static final DatabaseHelper _dbHelper = DatabaseHelper();

  static Future<void> insertSampleData() async {
    try {
      // Check if data already exists
      final existingMembers = await _dbHelper.getMembers();
      if (existingMembers.isNotEmpty) return;

      // Sample Members
      final members = [
        Member(
          name: 'John Smith',
          email: 'john.smith@email.com',
          phone: '+1234567890',
          address: '123 Main Street, City, State 12345',
          membershipPlan: 'Premium Yearly',
          joinDate: DateTime.now().subtract(const Duration(days: 90)),
          status: 'Active',
          emergencyContact: '+1234567891',
        ),
        Member(
          name: 'Sarah Johnson',
          email: 'sarah.johnson@email.com',
          phone: '+1234567892',
          address: '456 Oak Avenue, City, State 12345',
          membershipPlan: 'Monthly',
          joinDate: DateTime.now().subtract(const Duration(days: 60)),
          status: 'Active',
          emergencyContact: '+1234567893',
        ),
        Member(
          name: 'Mike Wilson',
          email: 'mike.wilson@email.com',
          phone: '+1234567894',
          address: '789 Pine Road, City, State 12345',
          membershipPlan: 'Quarterly',
          joinDate: DateTime.now().subtract(const Duration(days: 120)),
          status: 'Active',
          emergencyContact: '+1234567895',
        ),
        Member(
          name: 'Emily Brown',
          email: 'emily.brown@email.com',
          phone: '+1234567896',
          address: '321 Elm Street, City, State 12345',
          membershipPlan: 'Half Yearly',
          joinDate: DateTime.now().subtract(const Duration(days: 30)),
          status: 'Active',
          emergencyContact: '+1234567897',
        ),
        Member(
          name: 'David Lee',
          email: 'david.lee@email.com',
          phone: '+1234567898',
          address: '654 Maple Drive, City, State 12345',
          membershipPlan: 'Premium Monthly',
          joinDate: DateTime.now().subtract(const Duration(days: 180)),
          status: 'Inactive',
          emergencyContact: '+1234567899',
        ),
      ];

      // Insert members and collect their IDs
      List<int> memberIds = [];
      for (final member in members) {
        final id = await _dbHelper.insertMember(member);
        memberIds.add(id);
      }

      // Sample Fees
      final fees = [
        // John Smith fees
        Fee(
          memberId: memberIds[0],
          amount: 2500.0,
          dueDate: DateTime.now().subtract(const Duration(days: 30)),
          paymentDate: DateTime.now().subtract(const Duration(days: 25)),
          status: 'Paid',
          paymentMethod: 'Credit Card',
          description: 'Annual Premium Membership Fee',
        ),
        Fee(
          memberId: memberIds[0],
          amount: 2500.0,
          dueDate: DateTime.now().add(const Duration(days: 335)),
          status: 'Pending',
          description: 'Annual Premium Membership Fee - Next Year',
        ),

        // Sarah Johnson fees
        Fee(
          memberId: memberIds[1],
          amount: 800.0,
          dueDate: DateTime.now().subtract(const Duration(days: 15)),
          paymentDate: DateTime.now().subtract(const Duration(days: 10)),
          status: 'Paid',
          paymentMethod: 'Cash',
          description: 'Monthly Membership Fee',
        ),
        Fee(
          memberId: memberIds[1],
          amount: 800.0,
          dueDate: DateTime.now().add(const Duration(days: 15)),
          status: 'Pending',
          description: 'Monthly Membership Fee',
        ),

        // Mike Wilson fees
        Fee(
          memberId: memberIds[2],
          amount: 2100.0,
          dueDate: DateTime.now().subtract(const Duration(days: 5)),
          status: 'Pending',
          description: 'Quarterly Membership Fee',
        ),

        // Emily Brown fees
        Fee(
          memberId: memberIds[3],
          amount: 4200.0,
          dueDate: DateTime.now().add(const Duration(days: 150)),
          status: 'Pending',
          description: 'Half Yearly Membership Fee',
        ),

        // David Lee fees (overdue)
        Fee(
          memberId: memberIds[4],
          amount: 1200.0,
          dueDate: DateTime.now().subtract(const Duration(days: 45)),
          status: 'Pending',
          description: 'Premium Monthly Membership Fee',
        ),
      ];

      for (final fee in fees) {
        await _dbHelper.insertFee(fee);
      }

      // Sample Attendance (for today and yesterday)
      final attendanceRecords = [
        // Today's attendance
        Attendance(
          memberId: memberIds[0],
          checkInTime: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        Attendance(
          memberId: memberIds[1],
          checkInTime: DateTime.now().subtract(
            const Duration(hours: 1, minutes: 30),
          ),
        ),
        Attendance(
          memberId: memberIds[2],
          checkInTime: DateTime.now().subtract(const Duration(hours: 3)),
          checkOutTime: DateTime.now().subtract(const Duration(hours: 1)),
        ),

        // Yesterday's attendance
        Attendance(
          memberId: memberIds[0],
          checkInTime: DateTime.now().subtract(
            const Duration(days: 1, hours: 2),
          ),
          checkOutTime: DateTime.now().subtract(
            const Duration(days: 1, hours: 1),
          ),
        ),
        Attendance(
          memberId: memberIds[3],
          checkInTime: DateTime.now().subtract(
            const Duration(days: 1, hours: 1, minutes: 45),
          ),
          checkOutTime: DateTime.now().subtract(
            const Duration(days: 1, minutes: 30),
          ),
        ),
      ];

      for (final attendance in attendanceRecords) {
        await _dbHelper.insertAttendance(attendance);
      }

      print('Sample data inserted successfully!');
    } catch (e) {
      print('Error inserting sample data: $e');
    }
  }
}
