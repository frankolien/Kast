import 'dart:async';

import 'package:flutter/foundation.dart';

class BlocRefresh extends ChangeNotifier {
  BlocRefresh(Stream<Object?> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    unawaited(_sub.cancel());
    super.dispose();
  }
}
