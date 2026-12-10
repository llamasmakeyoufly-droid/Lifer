import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/domain/milestones.dart';

void main() {
  test('the first milestones come close together', () {
    expect(Milestones.next(0), 10);
    expect(Milestones.next(9), 10);
    expect(Milestones.next(10), 25);
    expect(Milestones.next(120), 150);
    expect(Milestones.next(999), 1000);
  });

  test('then every 500 to 5,000, and every 1,000 after', () {
    expect(Milestones.next(1000), 1500);
    expect(Milestones.next(4999), 5000);
    expect(Milestones.next(5000), 6000);
    expect(Milestones.next(12345), 13000);
  });

  test('the last milestone reached', () {
    expect(Milestones.previous(0), 0);
    expect(Milestones.previous(9), 0);
    expect(Milestones.previous(10), 10);
    expect(Milestones.previous(999), 750);
    expect(Milestones.previous(1000), 1000);
    expect(Milestones.previous(4999), 4500);
    expect(Milestones.previous(12345), 12000);
  });
}
