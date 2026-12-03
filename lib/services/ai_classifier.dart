class ComplaintClassification {
  const ComplaintClassification(this.category, this.priority);
  final String category, priority;
}

/// Deterministic offline classifier. An optional remote classifier can be added
/// by supplying an endpoint, but no key or network service is required by default.
class AiClassifier {
  static const _terms = <String, List<String>>{
    'Road': [
      'pothole',
      'road',
      'street',
      'pavement',
      'sidewalk',
      'crack',
      'traffic light',
      'signal'
    ],
    'Water': [
      'water',
      'leak',
      'pipe',
      'drain',
      'sewage',
      'flood',
      'tap',
      'overflow'
    ],
    'Electricity': [
      'electric',
      'power',
      'wire',
      'light pole',
      'streetlight',
      'blackout',
      'transformer',
      'sparking'
    ],
    'Garbage': [
      'garbage',
      'trash',
      'waste',
      'rubbish',
      'dump',
      'litter',
      'bin',
      'unclean'
    ],
  };
  static ComplaintClassification classify(String text) {
    final t = text.toLowerCase();
    var category = 'Other';
    var best = 0;
    for (final entry in _terms.entries) {
      final count = entry.value.where(t.contains).length;
      if (count > best) {
        best = count;
        category = entry.key;
      }
    }
    final high = [
      'urgent',
      'danger',
      'dangerous',
      'emergency',
      'sparking',
      'exposed wire',
      'burst',
      'flood',
      'accident',
      'injury'
    ];
    final medium = [
      'broken',
      'leak',
      'blocked',
      'overflow',
      'pothole',
      'outage',
      'smell',
      'damage'
    ];
    final priority = high.any(t.contains)
        ? 'High'
        : medium.any(t.contains)
            ? 'Medium'
            : 'Low';
    return ComplaintClassification(category, priority);
  }
}
