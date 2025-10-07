class Member {
  final int? id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String membershipPlan;
  final DateTime joinDate;
  final String status;
  final String? profileImage;
  final String emergencyContact;
  final DateTime? lastVisit;

  Member({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.membershipPlan,
    required this.joinDate,
    this.status = 'Active',
    this.profileImage,
    required this.emergencyContact,
    this.lastVisit,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'membership_plan': membershipPlan,
      'join_date': joinDate.toIso8601String(),
      'status': status,
      'profile_image': profileImage,
      'emergency_contact': emergencyContact,
      'last_visit': lastVisit?.toIso8601String(),
    };
  }

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'],
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      membershipPlan: map['membership_plan'] ?? '',
      joinDate: DateTime.parse(map['join_date']),
      status: map['status'] ?? 'Active',
      profileImage: map['profile_image'],
      emergencyContact: map['emergency_contact'] ?? '',
      lastVisit: map['last_visit'] != null
          ? DateTime.parse(map['last_visit'])
          : null,
    );
  }

  Member copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? membershipPlan,
    DateTime? joinDate,
    String? status,
    String? profileImage,
    String? emergencyContact,
    DateTime? lastVisit,
  }) {
    return Member(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      membershipPlan: membershipPlan ?? this.membershipPlan,
      joinDate: joinDate ?? this.joinDate,
      status: status ?? this.status,
      profileImage: profileImage ?? this.profileImage,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      lastVisit: lastVisit ?? this.lastVisit,
    );
  }
}
