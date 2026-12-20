import 'package:dio/dio.dart';
import 'package:feature_home/src/data/dtos/account_dto.dart';

class AccountsRemoteDataSource {
  const AccountsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<AccountDto>> getAccounts() async {
    final res = await _dio.get<Map<String, Object?>>('/wms/v1/accounts');
    final data = res.data!['data']! as List<Object?>;
    return [for (final item in data) AccountDto.fromJson(item! as Map<String, Object?>)];
  }
}
