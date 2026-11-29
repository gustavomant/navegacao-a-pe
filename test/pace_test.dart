import 'package:caminhar/features/pace/pace_model.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/scenarios/scenarios_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pace learns from walks and adjusts estimates', () {
    var pace = const PersonalPace();
    expect(pace.adjust(30), 30);
    pace = pace.learn(1.1);
    expect(pace.walks, 1);
    expect(pace.adjust(30), 33);
    expect(pace.percentVsAverage, 10);
    pace = pace.learn(1);
    expect(pace.factor, closeTo(1.07, 0.001));
    expect(const PersonalPace().learn(5).factor, 1.6);
  });

  test('every bundled route has elevation and a measurable slope', () {
    for (final scenario in scenarios) {
      for (final route in scenario.routes) {
        expect(route.elevations, hasLength(route.points.length));
        final cumulative = Geo.cumulative(route.points);
        final slopes = [
          for (var i = 1; i < route.points.length; i++)
            route.slopeAt(i, cumulative),
        ].whereType<double>();
        expect(slopes, isNotEmpty);
        expect(slopes.every((s) => s.abs() <= 20), isTrue);
      }
    }
  });
}
