import 'package:feature_home/src/domain/entities/account.dart';
import 'package:kast_core/kast_core.dart';

class AccountDto {
  const AccountDto({
    required this.id,
    required this.type,
    required this.asset,
    required this.available,
    this.pending,
    this.apyBps,
  });

  factory AccountDto.fromJson(Map<String, Object?> json) => AccountDto(
    id: json['id']! as String,
    type: json['type']! as String,
    asset: json['asset']! as String,
    available: json['available']! as int,
    pending: json['pending'] as int?,
    apyBps: json['apy_bps'] as int?,
  );

  final String id;
  final String type;
  final String asset;
  final int available;
  final int? pending;
  final int? apyBps;

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type,
    'asset': asset,
    'available': available,
    'pending': pending,
    'apy_bps': apyBps,
  };

  Account? toEntity() {
    final kind = AccountType.values.where((t) => t.name == type).firstOrNull;
    if (kind == null) return null;
    return Account(
      id: id,
      type: kind,
      available: Money(available, asset),
      pending: pending == null ? null : Money(pending!, asset),
      apyBps: apyBps,
    );
  }
}
