import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum KastIcons {
  home,
  accounts,
  twoWay,
  cards,
  coins,
  add,
  bank,
  qr,
  more,
  rewards,
  referMan,
  waiter,
  verifiedBadge,
  show,
  hide,
  chevronRight,
  freeze,
  search,
  inBound,
  outBound,
  usersSingle,
  arrowLeft,
  faceId,
  contacts,
  file,
  identify,
  shieldVerify,
  camera,
  check,
  warning,
  userCheck;

  String get asset {
    final file = name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');
    return 'assets/icons/$file.svg';
  }
}

class KastIcon extends StatelessWidget {
  const KastIcon(this.icon, {super.key, this.size = 24, this.color, this.semanticLabel});

  final KastIcons icon;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? IconTheme.of(context).color ?? const Color(0xFFF2F2F2);
    return SvgPicture.asset(
      icon.asset,
      package: 'kast_ui_kit',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
    );
  }
}
