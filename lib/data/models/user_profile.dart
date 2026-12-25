class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String college;
  final String department;
  final String semester;
  final String bio;
  final String avatarUrl;
  final bool isVerified;
  final double rating;
  final int reviewCount;
  final int completedTransactions;
  final DateTime memberSince;
  final bool isOnline;
  final bool isSuspended;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.college,
    required this.department,
    required this.semester,
    required this.bio,
    required this.avatarUrl,
    this.isVerified = false,
    this.rating = 4.8,
    this.reviewCount = 0,
    this.completedTransactions = 0,
    required this.memberSince,
    this.isOnline = false,
    this.isSuspended = false,
  });

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? college,
    String? department,
    String? semester,
    String? bio,
    String? avatarUrl,
    bool? isVerified,
    double? rating,
    int? reviewCount,
    int? completedTransactions,
    bool? isOnline,
    bool? isSuspended,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      college: college ?? this.college,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      completedTransactions:
          completedTransactions ?? this.completedTransactions,
      memberSince: memberSince,
      isOnline: isOnline ?? this.isOnline,
      isSuspended: isSuspended ?? this.isSuspended,
    );
  }
}
