import 'package:flutter/material.dart';

class Member {
  int? id;
  String name;
  String phone;
  String plan;

  Member({this.id, required this.name, required this.phone, required this.plan});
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
        title: Text('Gym Management'),
        backgroundColor: Colors.blue,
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
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Members'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Fees'),
          BottomNavigationBarItem(icon: Icon(Icons.access_time), label: 'Attendance'),
        ],
      ),
    );
  }

  void _addMember(Member member) {
    setState(() {
      member.id = members.length + 1;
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
      body: members.isEmpty
          ? Center(child: Text('No members yet'))
          : ListView.builder(
              itemCount: members.length,
              itemBuilder: (context, index) {
                final member = members[index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(member.name[0])),
                    title: Text(member.name),
                    subtitle: Text('${member.phone} - ${member.plan}'),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => onMemberDeleted(member),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMemberDialog(context),
        child: Icon(Icons.add),
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    String selectedPlan = 'Monthly';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Member'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(labelText: 'Phone'),
            ),
            SizedBox(height: 16),
            DropdownButton<String>(
              value: selectedPlan,
              items: ['Monthly', 'Quarterly', 'Yearly'].map((plan) {
                return DropdownMenuItem(value: plan, child: Text(plan));
              }).toList(),
              onChanged: (value) => selectedPlan = value!,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && phoneController.text.isNotEmpty) {
                onMemberAdded(Member(
                  name: nameController.text,
                  phone: phoneController.text,
                  plan: selectedPlan,
                ));
                Navigator.pop(context);
              }
            },
            child: Text('Add'),
          ),
        ],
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
    return widget.members.isEmpty
        ? Center(child: Text('No members to show fees'))
        : ListView.builder(
            itemCount: widget.members.length,
            itemBuilder: (context, index) {
              final member = widget.members[index];
              final isPaid = feePaid[member.id] ?? false;
              final feeAmount = _getFeeAmount(member.plan);

              return Card(
                margin: EdgeInsets.all(8),
                child: ListTile(
                  leading: CircleAvatar(child: Text(member.name[0])),
                  title: Text(member.name),
                  subtitle: Text('Fee: ₹$feeAmount - ${member.plan}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isPaid ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isPaid ? 'Paid' : 'Pending',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                      SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            feePaid[member.id!] = !isPaid;
                          });
                        },
                        child: Text(isPaid ? 'Mark Unpaid' : 'Mark Paid'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }

  int _getFeeAmount(String plan) {
    switch (plan) {
      case 'Monthly':
        return 1000;
      case 'Quarterly':
        return 2500;
      case 'Yearly':
        return 8000;
      default:
        return 1000;
    }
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
    return widget.members.isEmpty
        ? Center(child: Text('No members to mark attendance'))
        : Column(
            children: [
              Container(
                padding: EdgeInsets.all(16),
                color: Colors.blue[50],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Today\'s Attendance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('${todayAttendance.length}/${widget.members.length}', style: TextStyle(fontSize: 16)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: widget.members.length,
                  itemBuilder: (context, index) {
                    final member = widget.members[index];
                    final isPresent = todayAttendance.contains(member.id);

                    return Card(
                      margin: EdgeInsets.all(8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isPresent ? Colors.green : Colors.grey,
                          child: Text(member.name[0]),
                        ),
                        title: Text(member.name),
                        subtitle: Text(member.phone),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isPresent ? Colors.red : Colors.green,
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
                          child: Text(isPresent ? 'Mark Absent' : 'Mark Present'),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
  }
}