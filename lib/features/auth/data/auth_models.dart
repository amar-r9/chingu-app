class ChinguUser {
  ChinguUser({required this.id, this.email, this.name, this.photoUrl});

  final String id;
  final String? email;
  final String? name;
  final String? photoUrl;

  /// First name for friendly copy, if Google gave us one.
  String? get firstName {
    final n = name?.trim();
    if (n == null || n.isEmpty) return null;
    return n.split(RegExp(r'\s+')).first;
  }

  factory ChinguUser.fromJson(Map<String, dynamic> j) => ChinguUser(
    id: '${j['id']}',
    email: j['email'] as String?,
    name: j['name'] as String?,
    photoUrl: j['photoUrl'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    if (email != null) 'email': email,
    if (name != null) 'name': name,
    if (photoUrl != null) 'photoUrl': photoUrl,
  };
}

class AuthResult {
  AuthResult({
    required this.accessToken,
    required this.refreshToken,
    required this.isNewUser,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final bool isNewUser;
  final ChinguUser user;

  factory AuthResult.fromJson(Map<String, dynamic> j) => AuthResult(
    accessToken: j['accessToken'] as String,
    refreshToken: j['refreshToken'] as String,
    isNewUser: j['isNewUser'] as bool? ?? false,
    user: ChinguUser.fromJson((j['user'] as Map).cast<String, dynamic>()),
  );
}
