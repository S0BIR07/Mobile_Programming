import 'package:flutter_test/flutter_test.dart';
import 'package:tm_classifier/services/classifier.dart';

void main() {
  test('parseLabels parses standard LF lines', () {
    const raw = '0 Mug\n1 Bottle\n2 Keys\n';
    expect(parseLabels(raw), ['Mug', 'Bottle', 'Keys']);
  });

  test('parseLabels handles Windows CRLF, blank lines, and multi-word labels', () {
    const raw = '0 Mug\r\n1 Water bottle\r\n2 Car keys\r\n\r\n   \r\n';
    expect(parseLabels(raw), ['Mug', 'Water bottle', 'Car keys']);
  });
}