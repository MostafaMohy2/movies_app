import '../../domain/entities/user_profile_entity.dart';

class UserProfileModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String avatarAsset;

  const UserProfileModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatarAsset,
  });

  factory UserProfileModel.fromMap(
    Map<String, dynamic> map, {
    required String fallbackUid,
    String fallbackName = '',
    String fallbackEmail = '',
    String fallbackAvatar = '',
  }) {
    final String? rawAsset = map['avatarAsset'] as String?;
    final int? avatarIndex = (map['avatarIndex'] as num?)?.toInt();
    String resolvedAvatar = rawAsset ?? '';
    if (resolvedAvatar.isEmpty &&
        avatarIndex != null &&
        avatarIndex >= 0 &&
        avatarIndex < kProfileAvatarAssets.length) {
      resolvedAvatar = kProfileAvatarAssets[avatarIndex];
    }
    if (resolvedAvatar.isEmpty) {
      resolvedAvatar = fallbackAvatar.isNotEmpty
          ? fallbackAvatar
          : kProfileAvatarAssets.first;
    }
    return UserProfileModel(
      uid: (map['uid'] as String?) ?? fallbackUid,
      name: (map['name'] as String?) ?? fallbackName,
      email: (map['email'] as String?) ?? fallbackEmail,
      phone: (map['phone'] as String?) ?? '',
      avatarAsset: resolvedAvatar,
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'name': name,
    'email': email,
    'phone': phone,
    'avatarAsset': avatarAsset,
    'avatarIndex': kProfileAvatarAssets.indexOf(avatarAsset).clamp(0, 8),
  };

  UserProfileEntity toEntity() => UserProfileEntity(
    uid: uid,
    name: name,
    email: email,
    phone: phone,
    avatarAsset: avatarAsset,
  );
}
