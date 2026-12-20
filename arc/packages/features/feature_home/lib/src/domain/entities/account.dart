import 'package:equatable/equatable.dart';
import 'package:kast_core/kast_core.dart';

enum AccountType { spend, reserve }

class Account extends Equatable {
  const Account({required this.id, required this.type, required this.available, this.pending, this.apyBps});

  final String id;
  final AccountType type;

  final Money available;

  final Money? pending;

  final int? apyBps;

  @override
  List<Object?> get props => [id, type, available, pending, apyBps];
}
