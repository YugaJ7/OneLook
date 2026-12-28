import 'package:onelook/data/models/health_metric.dart';

class MetricInsight {
  final String description;
  final List<String> tips;

  const MetricInsight({required this.description, required this.tips});
}

const insightsDisclaimer = 'These are general tips, not medical advice.';

const Map<HealthMetric, MetricInsight> metricInsights = {
  HealthMetric.breathRate: MetricInsight(
    description:
        "A person's respiratory rate is the number of breaths you take per "
        'minute. The normal respiration rate for an adult at rest is 12 to '
        '20 breaths per minute. A respiration rate under 12 or over 25 '
        'breaths per minute while resting is considered abnormal.',
    tips: [
      'Try to complete one Breath Training every day',
      "Don't smoke!",
      'Control your diet',
      'Do not get stressed',
    ],
  ),
  HealthMetric.heartRate: MetricInsight(
    description:
        'Resting heart rate is the number of times your heart beats per minute '
        'when you are calm and still. For most adults, a typical resting '
        'heart rate is between 60 and 100 beats per minute.',
    tips: [
      'Aim for regular moderate movement most days of the week',
      'Keep a steady sleep schedule and wind down before bed',
      'Stay hydrated throughout the day',
      'Notice how caffeine or stress affects your daily readings',
    ],
  ),
  HealthMetric.bloodPressure: MetricInsight(
    description:
        'Blood pressure measures the force of blood pushing against artery '
        'walls, shown as systolic (upper) over diastolic (lower) pressure in '
        'mmHg. Readings can vary with activity, posture, and rest.',
    tips: [
      'Sit quietly for a few minutes before taking a reading',
      'Include potassium-rich foods and limit excess sodium',
      'Build gentle daily activity into your routine',
      'Manage daily stress with short breathing breaks',
    ],
  ),
  HealthMetric.ecg: MetricInsight(
    description:
        'An electrocardiogram (ECG) records the electrical signals of your '
        'heart. Tracking daily results helps you notice whether your rhythm '
        'generally appears regular over the week.',
    tips: [
      'Take readings while seated and still for consistent results',
      'Keep a consistent routine for sleep and hydration',
      'Balance daily activity with adequate rest',
      'Share unusual patterns with a qualified clinician',
    ],
  ),
  HealthMetric.temperature: MetricInsight(
    description:
        'Body temperature reflects your body\u2019s natural heat balance. '
        'Normal adult readings are typically around 36.1 to 37.2 °C and can '
        'shift slightly by time of day.',
    tips: [
      'Measure at a similar time each day for easier comparison',
      'Drink plenty of fluids, especially in warm weather',
      'Wear breathable layers to stay comfortable',
      'Get enough rest when you feel unusually warm or chilled',
    ],
  ),
};
