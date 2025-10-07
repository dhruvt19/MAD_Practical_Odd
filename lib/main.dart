import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PowerFit Gym',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Member {
  int? id;
  String name;
  String phone;
  String plan;
  String email;
  DateTime joinDate;

  Member({
    this.id, 
    required this.name, 
    required this.phone, 
    required this.plan,
    required this.email,
    required this.joinDate,
  });
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Member> members = [];
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.fitness_center, color: Colors.white),
            SizedBox(width: 8),
            Text('PowerFit Gym', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: IndexedStack(
        index: currentIndex,
        children: [
          MembersTab(members: members, onMemberAdded: _addMember, onMemberDeleted: _deleteMember),
          FeesTab(members: members),
          AttendanceTab(members: members),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.people), 
            label: 'Members',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.payment), 
            label: 'Fees',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.access_time), 
            label: 'Attendance',
          ),
        ],
      ),
    );
  }

  void _addMember(Member member) {
    setState(() {
      member.id = DateTime.now().millisecondsSinceEpoch;
      members.add(member);
    });
  }

  void _deleteMember(Member member) {
    setState(() {
      members.remove(member);
    });
  }
}

class MembersTab extends StatelessWidget {
  final List<Member> members;
  final Function(Member) onMemberAdded;
  final Function(Member) onMemberDeleted;

  MembersTab({required this.members, required this.onMemberAdded, required this.onMemberDeleted});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Header with stats
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[600]!, Colors.green[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Total Members',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                Text(
                  '${members.length}',
                  style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          // Members list
          Expanded(
            child: members.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 100, color: Colors.grey[300]),
                        SizedBox(height: 20),
                        Text('No members yet', style: TextStyle(fontSize: 20, color: Colors.grey[600])),
                        SizedBox(height: 10),
                        Text('Tap the + button to add your first member', style: TextStyle(color: Colors.grey[500])),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: members.length,
                    itemBuilder: (context, index) {
                      final member = members[index];
                      return Card(
                        margin: EdgeInsets.only(bottom: 12),
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: EdgeInsets.all(16),
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundColor: Colors.green[100],
                            child: Text(
                              member.name[0].toUpperCase(),
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[700], fontSize: 18),
                            ),
                          ),
                          title: Text(
                            member.name,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.phone, size: 14, color: Colors.grey[600]),
                                  SizedBox(width: 4),
                                  Text(member.phone, style: TextStyle(color: Colors.grey[600])),
                                ],
                              ),
                              SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.email, size: 14, color: Colors.grey[600]),
                                  SizedBox(width: 4),
                                  Text(member.email, style: TextStyle(color: Colors.grey[600])),
                                ],
                              ),
                              SizedBox(height: 4),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${member.plan} Plan',
                                  style: TextStyle(fontSize: 12, color: Colors.green[700], fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: Icon(Icons.delete_outline, color: Colors.red[400]),
                            onPressed: () => _showDeleteDialog(context, member),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMemberDialog(context),
        backgroundColor: Colors.green[700],
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, Member member) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Member'),
        content: Text('Are you sure you want to delete ${member.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              onMemberDeleted(member);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    String selectedPlan = 'Monthly';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Add New Member', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedPlan,
                  decoration: InputDecoration(
                    labelText: 'Membership Plan',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    prefixIcon: Icon(Icons.fitness_center),
                  ),
                  items: [
                    DropdownMenuItem(value: 'Monthly', child: Text('Monthly - ₹1,000')),
                    DropdownMenuItem(value: 'Quarterly', child: Text('Quarterly - ₹2,500')),
                    DropdownMenuItem(value: 'Yearly', child: Text('Yearly - ₹8,000')),
                  ],
                  onChanged: (value) => setState(() => selectedPlan = value!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && 
                    phoneController.text.isNotEmpty && 
                    emailController.text.isNotEmpty) {
                  onMemberAdded(Member(
                    name: nameController.text,
                    phone: phoneController.text,
                    email: emailController.text,
                    plan: selectedPlan,
                    joinDate: DateTime.now(),
                  ));
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
              child: Text('Add Member', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class FeesTab extends StatefulWidget {
  final List<Member> members;
  FeesTab({required this.members});

  @override
  _FeesTabState createState() => _FeesTabState();
}

class _FeesTabState extends State<FeesTab> {
  Map<int, bool> feePaid = {};

  @override
  Widget build(BuildContext context) {
    final totalRevenue = _calculateTotalRevenue();
    final pendingAmount = _calculatePendingAmount();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Stats Header
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[600]!, Colors.green[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text('Revenue', style: TextStyle(color: Colors.white, fontSize: 14)),
                      Text('₹$totalRevenue', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(height: 40, width: 1, color: Colors.white.withOpacity(0.5)),
                Expanded(
                  child: Column(
                    children: [
                      Text('Pending', style: TextStyle(color: Colors.white, fontSize: 14)),
                      Text('₹$pendingAmount', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Fees List
          Expanded(
            child: widget.members.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.payment, size: 100, color: Colors.grey[300]),
                        SizedBox(height: 20),
                        Text('No fee records', style: TextStyle(fontSize: 20, color: Colors.grey[600])),
                        SizedBox(height: 10),
                        Text('Add members to manage their fees', style: TextStyle(color: Colors.grey[500])),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: widget.members.length,
                    itemBuilder: (context, index) {
                      final member = widget.members[index];
                      final isPaid = feePaid[member.id] ?? false;
                      final feeAmount = _getFeeAmount(member.plan);

                      return Card(
                        margin: EdgeInsets.only(bottom: 12),
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: EdgeInsets.all(16),
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundColor: isPaid ? Colors.green[100] : Colors.orange[100],
                            child: Icon(
                              isPaid ? Icons.check_circle : Icons.schedule,
                              color: isPaid ? Colors.green[700] : Colors.orange[700],
                            ),
                          ),
                          title: Text(member.name, style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 4),
                              Text('₹$feeAmount - ${member.plan} Plan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                              SizedBox(height: 4),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isPaid ? Colors.green[100] : Colors.red[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  isPaid ? 'PAID' : 'PENDING',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isPaid ? Colors.green[700] : Colors.red[700],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isPaid ? Colors.red[400] : Colors.green[700],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              setState(() {
                                feePaid[member.id!] = !isPaid;
                              });
                            },
                            child: Text(
                              isPaid ? 'Mark Unpaid' : 'Mark Paid',
                              style: TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  int _getFeeAmount(String plan) {
    switch (plan) {
      case 'Monthly': return 1000;
      case 'Quarterly': return 2500;
      case 'Yearly': return 8000;
      default: return 1000;
    }
  }

  int _calculateTotalRevenue() {
    int total = 0;
    for (var member in widget.members) {
      if (feePaid[member.id] == true) {
        total += _getFeeAmount(member.plan);
      }
    }
    return total;
  }

  int _calculatePendingAmount() {
    int total = 0;
    for (var member in widget.members) {
      if (feePaid[member.id] != true) {
        total += _getFeeAmount(member.plan);
      }
    }
    return total;
  }
}

class AttendanceTab extends StatefulWidget {
  final List<Member> members;
  AttendanceTab({required this.members});

  @override
  _AttendanceTabState createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab> {
  Set<int> todayAttendance = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Attendance Header
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[600]!, Colors.green[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Today\'s Attendance', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${todayAttendance.length}/${widget.members.length}',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          // Attendance List
          Expanded(
            child: widget.members.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.access_time, size: 100, color: Colors.grey[300]),
                        SizedBox(height: 20),
                        Text('No attendance records', style: TextStyle(fontSize: 20, color: Colors.grey[600])),
                        SizedBox(height: 10),
                        Text('Add members to mark their attendance', style: TextStyle(color: Colors.grey[500])),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: widget.members.length,
                    itemBuilder: (context, index) {
                      final member = widget.members[index];
                      final isPresent = todayAttendance.contains(member.id);

                      return Card(
                        margin: EdgeInsets.only(bottom: 12),
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: EdgeInsets.all(16),
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundColor: isPresent ? Colors.green[100] : Colors.grey[200],
                            child: Icon(
                              isPresent ? Icons.check_circle : Icons.person_outline,
                              color: isPresent ? Colors.green[700] : Colors.grey[600],
                              size: 30,
                            ),
                          ),
                          title: Text(member.name, style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 4),
                              Text(member.phone, style: TextStyle(color: Colors.grey[600])),
                              SizedBox(height: 4),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isPresent ? Colors.green[100] : Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  isPresent ? 'PRESENT' : 'ABSENT',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isPresent ? Colors.green[700] : Colors.grey[600],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isPresent ? Colors.red[400] : Colors.green[700],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              setState(() {
                                if (isPresent) {
                                  todayAttendance.remove(member.id);
                                } else {
                                  todayAttendance.add(member.id!);
                                }
                              });
                            },
                            child: Text(
                              isPresent ? 'Mark Absent' : 'Mark Present',
                              style: TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}