import 'package:trelza_peekpub/core/themes/status_colors.dart';

enum UpdateStatus {
  upToDate,
  updateAvailable;

  StatusPair colorsFor(StatusColors colors) => switch (this) {
    upToDate => colors.good,
    updateAvailable => colors.update,
  };
}
