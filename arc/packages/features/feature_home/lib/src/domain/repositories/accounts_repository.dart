import 'package:feature_home/src/domain/entities/account.dart';
import 'package:kast_core/kast_core.dart';

abstract interface class AccountsRepository {
  Future<List<Account>?> cached();

  Future<Result<List<Account>>> fetch();
}
