import 'dart:math';

class MockDataFactory {
  static final _random = Random();

  static const _mockAvatars = [
    'https://api.dicebear.com/7.x/avataaars/svg?seed=user1',
    'https://api.dicebear.com/7.x/avataaars/svg?seed=user2',
    'https://api.dicebear.com/7.x/avataaars/svg?seed=user3',
  ];

  static const _mockDomains = ['gmail.com', 'outlook.com', 'company.cn'];

  static Map<String, dynamic> createMockUser({String? id}) {
    final index = _random.nextInt(9999);
    final domain = _mockDomains[_random.nextInt(_mockDomains.length)];
    final now = DateTime.now();
    final created = now.subtract(Duration(days: _random.nextInt(365)));

    return {
      'id': id ?? 'usr_${index.toString().padLeft(6, '0')}',
      'email': 'user${index}@$domain',
      'display_name': 'User_${index}',
      'avatar_url': _mockAvatars[_random.nextInt(_mockAvatars.length)],
      'role': ['admin', 'editor', 'viewer'][_random.nextInt(3)],
      'created_at': created.toIso8601String(),
      'updated_at':
          created.add(Duration(days: _random.nextInt(30))).toIso8601String(),
    };
  }

  static List<Map<String, dynamic>> createMockUserList({
    int count = 20,
  }) =>
      List.generate(count, (_) => createMockUser());

  static Map<String, dynamic> createMockApiResponse({
    List<Map<String, dynamic>>? data,
    int page = 1,
    int total = 100,
  }) =>
      {
        'data': data ?? createMockUserList(count: 20),
        'meta': {
          'page': page,
          'per_page': 20,
          'total': total,
          'total_pages': (total / 20).ceil(),
        },
      };
}
