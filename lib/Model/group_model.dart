class GroupModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;

  GroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
  });

  factory GroupModel.fromMap(Map<String, dynamic> map, String id) {
    return GroupModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
    );
  }
}
