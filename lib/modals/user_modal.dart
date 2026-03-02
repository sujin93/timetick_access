class UserModel {
  final String name;
  final String userId;
  final String imagePath;
  final List<double> embedding;

  UserModel({
    required this.name,
    required this.userId,
    required this.imagePath,
    required this.embedding,
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "userid": userId,
    "imagePath": imagePath,
    "embedding": embedding,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'],
      userId: json['userid'],
      imagePath: json['imagePath'],
      embedding: List<double>.from(json['embedding']),
    );
  }
  @override
  String toString() {
    return 'UserModel(name: $name, userId: $userId, imagePath: $imagePath, embeddingLength: ${embedding})';
  }

}
