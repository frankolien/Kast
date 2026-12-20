import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

class KastLogo extends StatelessWidget {
  const KastLogo.full({this.height = 32, this.color, super.key}) : _asset = 'kast_full_logo.svg';
  const KastLogo.mark({this.height = 32, this.color, super.key}) : _asset = 'kast_k_logo.svg';

  final double height;
  final Color? color;
  final String _asset;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/$_asset',
    package: 'kast_ui_kit',
    height: height,
    colorFilter: color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
  );
}
