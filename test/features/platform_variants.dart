import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

const mobileAndDesktop = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
  TargetPlatform.linux,
  TargetPlatform.macOS,
  TargetPlatform.windows,
});
