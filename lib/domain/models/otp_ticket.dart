final class OtpTicket {
  const OtpTicket({required this.phone, required this.resendAfter});

  final String phone;
  final Duration resendAfter;
}
