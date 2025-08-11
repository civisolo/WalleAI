import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:mime/mime.dart';

Future<dynamic> receiveImage(String path, {String? mimeType, Uint8List? bytes}) async {
  debugPrint('receiveImage path: $path');
  mimeType ??= lookupMimeType(path);
  if (mimeType != 'image/png' &&
      mimeType != 'image/jpeg' &&
      mimeType != 'image/jpg' &&
      mimeType != 'image/webp' &&
      mimeType != 'image/gif') {
    return Exception('NOT_SUPPORT_IMAGE_FORMAT');
  }

  bytes ??= File(path).readAsBytesSync();
  final image = await decodeImageFromList(bytes);

  final base64Image = base64Encode(bytes);

  // 图片不能大于4M
  if (bytes.length > 4 * 1024 * 1024) {
    return Exception('IMAGE_TOO_LARGE');
  }
  var settingBox = Hive.box('setting');
  settingBox.put('imageBase64', 'data:$mimeType;base64,$base64Image');
  settingBox.put('imageWidth', image.width);
  settingBox.put('imageHeight', image.height);
  settingBox.put('currentModel', 1);
  return null;
}