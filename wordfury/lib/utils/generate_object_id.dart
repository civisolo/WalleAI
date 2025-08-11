import 'dart:math';
import 'dart:typed_data';
import 'package:hex/hex.dart';

String generateMongooseObjectId() {
  // 生成一个4字节的时间戳
  int timestamp = (DateTime.now().millisecondsSinceEpoch ~/ 1000);
  var timestampBytes = Uint8List(4)..buffer.asByteData().setInt32(0, timestamp, Endian.big);

  // 生成一个5字节的随机值
  var random = Random();
  var randomBytes = List<int>.generate(5, (_) => random.nextInt(256));

  // 生成一个3字节的递增计数器
  // 注意：这个例子中的计数器并不是真正递增的，实际应用中需要实现递增逻辑
  var counter = List<int>.generate(3, (_) => random.nextInt(256));

  // 合并所有字节并转换为十六进制字符串
  var bytes = timestampBytes + randomBytes + counter;
  return HEX.encode(bytes);
}