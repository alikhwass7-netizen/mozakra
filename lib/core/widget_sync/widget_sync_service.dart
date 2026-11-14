import 'package:flutter/services.dart';

import '../database/models.dart';

/// Bridges daily card & exam data to the iOS WidgetKit extension via App Groups (`group.com.mozakraone`).
class WidgetSyncService {
  static const MethodChannel _channel = MethodChannel('com.mozakraone/widget');

  Future<bool> syncSnapshot(WidgetSnapshot snapshot) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'syncWidgetData',
        snapshot.toChannelArgs(),
      );
      return result ?? false;
    } on MissingPluginException {
      // Non-iOS platforms and unit tests cleanly skip native WidgetKit reload.
      return false;
    } on PlatformException {
      return false;
    }
  }
}

