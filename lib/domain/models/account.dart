enum AccountStatus { invited, active, disabled }

final class Account {
  const Account({
    required this.id,
    required this.phone,
    required this.fullName,
    required this.status,
  });

  final String id;
  final String phone;
  final String fullName;
  final AccountStatus status;
}
