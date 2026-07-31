class AIConfig {
  final bool suggesterEnabled;
  final bool classifierEnabled;

  const AIConfig({
    this.suggesterEnabled = true,
    this.classifierEnabled = true,
  });

  AIConfig copyWith({bool? suggesterEnabled, bool? classifierEnabled}) {
    return AIConfig(
      suggesterEnabled: suggesterEnabled ?? this.suggesterEnabled,
      classifierEnabled: classifierEnabled ?? this.classifierEnabled,
    );
  }

  Map<String, dynamic> toMap() => {
        'suggesterEnabled': suggesterEnabled ? 1 : 0,
        'classifierEnabled': classifierEnabled ? 1 : 0,
      };

  factory AIConfig.fromMap(Map<String, dynamic> map) => AIConfig(
        suggesterEnabled: (map['suggesterEnabled'] as int) == 1,
        classifierEnabled: (map['classifierEnabled'] as int) == 1,
      );
}