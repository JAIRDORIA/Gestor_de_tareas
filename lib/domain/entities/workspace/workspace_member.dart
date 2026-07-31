enum WorkspaceRole { owner, admin, editor, viewer }

class WorkspaceMember {
  final String userId;
  final String name;
  final WorkspaceRole role;

  const WorkspaceMember({
    required this.userId,
    required this.name,
    required this.role,
  });

  WorkspaceMember copyWith({String? userId, String? name, WorkspaceRole? role}) {
    return WorkspaceMember(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'name': name,
        'role': role.name,
      };

  factory WorkspaceMember.fromMap(Map<String, dynamic> map) => WorkspaceMember(
        userId: map['userId'] as String,
        name: map['name'] as String,
        role: WorkspaceRole.values.byName(map['role'] as String),
      );
}