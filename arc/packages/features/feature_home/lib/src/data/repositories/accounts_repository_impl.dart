import 'package:feature_home/src/data/datasources/accounts_local_data_source.dart';
import 'package:feature_home/src/data/datasources/accounts_remote_data_source.dart';
import 'package:feature_home/src/domain/entities/account.dart';
import 'package:feature_home/src/domain/repositories/accounts_repository.dart';
import 'package:kast_api_client/kast_api_client.dart';
import 'package:kast_core/kast_core.dart';

class AccountsRepositoryImpl implements AccountsRepository {
  const AccountsRepositoryImpl(this._remote, this._local);

  final AccountsRemoteDataSource _remote;
  final AccountsLocalDataSource _local;

  @override
  Future<List<Account>?> cached() async => _local.read()?.map((d) => d.toEntity()).nonNulls.toList();

  @override
  Future<Result<List<Account>>> fetch() => guard(() async {
    final dtos = await _remote.getAccounts();
    await _local.write(dtos);
    return dtos.map((d) => d.toEntity()).nonNulls.toList();
  });
}
