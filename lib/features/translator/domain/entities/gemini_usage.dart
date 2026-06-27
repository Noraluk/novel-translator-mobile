class UsageQuota {
  const UsageQuota({required this.used, required this.limit});

  final int used;
  final int limit;

  double get fraction => limit <= 0 ? 0 : (used / limit).clamp(0.0, 1.0);
}

class GeminiUsage {
  const GeminiUsage({
    required this.model,
    required this.rpm,
    required this.tpm,
    required this.rpd,
  });

  final String model;
  final UsageQuota rpm;
  final UsageQuota tpm;
  final UsageQuota rpd;
}
