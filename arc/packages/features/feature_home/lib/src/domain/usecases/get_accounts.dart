import 'package:feature_home/src/domain/entities/account.dart';
import 'package:feature_home/src/domain/repositories/accounts_repository.dart';
import 'package:kast_core/kast_core.dart';

class GetAccounts {
  const GetAccounts(this._repo);

  final AccountsRepository _repo;

  Future<List<Account>?> cached() async => (await _repo.cached())?.sorted();

  Future<Result<List<Account>>> call() async => (await _repo.fetch()).map((list) => list.sorted());
}

extension on List<Account> {
  List<Account> sorted() => [...this]..sort((a, b) => a.type.index.compareTo(b.type.index));
}
