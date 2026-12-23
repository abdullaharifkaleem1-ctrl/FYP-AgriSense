import 'dart:io';

import 'package:flutter/widgets.dart';

ImageProvider<Object> createPhotoProvider(String path) => FileImage(File(path));
