import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class LocalImageStorage {
  Future<String> saveCover(XFile image) async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final coversDirectory = Directory('${appDirectory.path}/book_covers');
    await coversDirectory.create(recursive: true);

    final extension =
        RegExp(r'\.([a-zA-Z0-9]{1,5})$').firstMatch(image.name)?.group(0) ??
        '.jpg';
    final destination =
        '${coversDirectory.path}/${DateTime.now().microsecondsSinceEpoch}$extension';
    await image.saveTo(destination);
    return destination;
  }
}
