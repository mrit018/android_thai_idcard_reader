import 'package:flutter/services.dart';

import '../models/thai_id_card_data.dart';

class ThaiIdCardReaderService {
  ThaiIdCardReaderService();

  static const MethodChannel _channel = MethodChannel('thai_id_reader/methods');

  Future<List<Map<Object?, Object?>>> listConnectedReaders() async {
    final result = await _channel.invokeMethod<List<dynamic>>('listReaders');
    return (result ?? [])
        .map((item) => Map<Object?, Object?>.from(item as Map))
        .toList(growable: false);
  }

  Future<ThaiIdCardData> readCard({String? readerId}) async {
    final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
      'readThaiIdCard',
      {'readerId': readerId},
    );

    if (result == null) {
      throw PlatformException(
        code: 'READ_FAILED',
        message: 'Native layer returned empty payload',
      );
    }

    return ThaiIdCardData.fromMap(Map<Object?, Object?>.from(result));
  }
}
