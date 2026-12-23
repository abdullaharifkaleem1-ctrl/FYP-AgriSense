import 'package:flutter/widgets.dart';

ImageProvider<Object> createPhotoProvider(String path) => NetworkImage(path);
