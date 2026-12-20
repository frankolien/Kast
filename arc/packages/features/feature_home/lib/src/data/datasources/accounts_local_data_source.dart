import 'package:feature_home/src/data/dtos/account_dto.dart';
import 'package:kast_local_store/kast_local_store.dart';

class AccountsLocalDataSource {
  const AccountsLocalDataSource(this._box);

  final JsonBox _box;
  static const _key = 'accounts';

  List<AccountDto>? read() {
    final raw = _box.read(_key);
    if (raw is! List) return null;
    return [for (final item in raw) AccountDto.fromJson(Map<String, Object?>.from(item as Map))];
  }

  Future<void> write(List<AccountDto> accounts) => _box.write(_key, [for (final a in accounts) a.toJson()]);
}
