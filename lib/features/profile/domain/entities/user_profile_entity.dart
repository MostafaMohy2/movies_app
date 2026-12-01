const List<String> kProfileAvatarAssets = [
  'assets/images/Component 11 \u2013 1.png',
  'assets/images/Component 11 \u2013 2.png',
  'assets/images/Component 11 \u2013 4.png',
  'assets/images/Component 11 \u2013 5.png',
  'assets/images/Component 11 \u2013 6.png',
  'assets/images/Component 11 \u2013 7.png',
  'assets/images/Component 11 \u2013 8.png',
  'assets/images/Component 11 \u2013 9.png',
  'assets/images/Component 11 \u2013 10.png',
];

String resolveProfileAvatarAsset(String? candidate) {
  if (candidate != null && kProfileAvatarAssets.contains(candidate)) {
    return candidate;
  }
  return kProfileAvatarAssets.first;
}

class UserProfileEntity {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String avatarAsset;

  const UserProfileEntity({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatarAsset,
  });

  UserProfileEntity copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? avatarAsset,
  }) => UserProfileEntity(
    uid: uid ?? this.uid,
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    avatarAsset: avatarAsset ?? this.avatarAsset,
  );
}
