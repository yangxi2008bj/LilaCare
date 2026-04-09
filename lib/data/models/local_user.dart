/// 本地账号（密码为 salt + SHA-256，不上传服务器）
class LocalUserAccount {
  const LocalUserAccount({
    required this.id,
    required this.username,
    required this.passwordHash,
    required this.salt,
  });

  final String id;
  final String username;
  final String passwordHash;
  final String salt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'passwordHash': passwordHash,
        'salt': salt,
      };

  factory LocalUserAccount.fromJson(Map<String, dynamic> j) {
    return LocalUserAccount(
      id: j['id'] as String,
      username: j['username'] as String,
      passwordHash: j['passwordHash'] as String,
      salt: j['salt'] as String,
    );
  }
}
