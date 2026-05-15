class UserEntity {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool isGuest;

  UserEntity({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.isGuest = false,
  });

  factory UserEntity.guest() {
    return UserEntity(
      id: 'guest_user_id',
      email: 'guest@pennywise.app',
      displayName: 'Guest User',
      isGuest: true,
    );
  }
}
