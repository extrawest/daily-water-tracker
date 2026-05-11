/// Matches [kDailyGoalMinMl] / [kDailyGoalStepMl] in preferences_constants.
const int _minMl = 500;
const int _maxMl = 5000;
const int _stepMl = 50;
const int _mlPerKg = 35;

int snapDailyGoalMl(int raw) {
  var v = raw.clamp(_minMl, _maxMl);
  final offset = v - _minMl;
  v = _minMl + (offset / _stepMl).round() * _stepMl;
  return v.clamp(_minMl, _maxMl);
}

/// Daily ml target from body weight using ~35 ml/kg rule.
int goalMlFromWeightKg(int kg) => snapDailyGoalMl(kg * _mlPerKg);
