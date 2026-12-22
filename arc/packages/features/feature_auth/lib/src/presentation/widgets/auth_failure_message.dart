import 'package:kast_core/kast_core.dart';

String authFailureMessage(Failure failure) => switch (failure) {
  Network() => "Can't reach KAST. Check your connection.",
  Validation() => 'Enter a valid mobile number.',
  Server(code: 'phone_taken') => 'This number already has a KAST account. Log in instead.',
  Server(code: 'phone_not_registered') => "There's no KAST account with this number. Sign up instead.",
  Server(code: 'otp_invalid', :final details) => "That code isn't right. ${details['attempts_left']} tries left.",
  Server(code: 'otp_locked') => 'Too many wrong codes. Request a new one.',
  Server(code: 'otp_expired' || 'otp_used') => 'This code has expired. Request a new one.',
  Server(code: 'otp_resend_too_soon', :final message?) => message,
  _ => 'Something went wrong. Try again.',
};
