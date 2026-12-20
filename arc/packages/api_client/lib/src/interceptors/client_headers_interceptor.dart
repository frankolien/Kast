import 'package:dio/dio.dart';
import 'package:kast_api_client/src/client_info.dart';

class ClientHeadersInterceptor extends Interceptor {
  ClientHeadersInterceptor(this._info);

  final ClientInfo _info;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.addAll({
      'X-Device-ID': _info.deviceId,
      'X-App-Version': _info.appVersion,
      'X-Client-Platform': _info.platform,
      'X-Device-Timezone': DateTime.now().timeZoneName,
    });
    handler.next(options);
  }
}
