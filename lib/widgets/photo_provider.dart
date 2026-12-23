import 'package:flutter/widgets.dart';

import 'photo_provider_stub.dart'
    if (dart.library.io) 'photo_provider_io.dart'
    as platform;

/// Photos are decoded at a screen-friendly size (not full camera resolution),
/// which saves memory and keeps scrolling and transitions smooth.
ImageProvider<Object>? photoProvider(String? path) => path == null
    ? null
    : ResizeImage(platform.createPhotoProvider(path), width: 1000);
