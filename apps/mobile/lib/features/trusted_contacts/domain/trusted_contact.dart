enum TrustedContactChannel {
  sms('sms'),
  whatsapp('whatsapp'),
  call('call');

  const TrustedContactChannel(this.apiValue);
  final String apiValue;

  static TrustedContactChannel fromApi(String raw) {
    return TrustedContactChannel.values.firstWhere(
      (c) => c.apiValue == raw,
      orElse: () => TrustedContactChannel.sms,
    );
  }
}

class TrustedContact {
  const TrustedContact({
    required this.id,
    required this.name,
    required this.phoneE164,
    required this.channel,
  });

  final String id;
  final String name;
  final String phoneE164;
  final TrustedContactChannel channel;

  static TrustedContact fromJson(Map<String, dynamic> json) {
    return TrustedContact(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneE164: json['phoneE164'] as String,
      channel: TrustedContactChannel.fromApi(json['channel'] as String),
    );
  }
}
