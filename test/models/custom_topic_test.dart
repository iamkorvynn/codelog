import 'package:codelog/models/custom_topic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CustomTopic', () {
    test('serializes and deserializes UTC epoch millis cleanly', () {
      final createdUtc = DateTime.utc(2026, 12, 2, 10, 15);
      final topic = CustomTopic(
        id: 3,
        name: 'Segment Tree',
        createdAt: createdUtc.toLocal(),
      );

      final map = topic.toMap();
      expect(map['id'], 3);
      expect(map['name'], 'Segment Tree');
      expect(map['created_at'], createdUtc.millisecondsSinceEpoch);

      final restored = CustomTopic.fromMap(map);
      expect(restored.id, 3);
      expect(restored.name, 'Segment Tree');
      expect(restored.createdAt.isUtc, isFalse);
      expect(restored, equals(topic));
    });

    test('trims topic name and omits null id in toMap', () {
      final topic = CustomTopic(
        name: '  Trie  ',
        createdAt: DateTime.utc(2026, 12, 2),
      );
      final map = topic.toMap();
      expect(map.containsKey('id'), isFalse);
      expect(map['name'], 'Trie');
    });
  });
}
