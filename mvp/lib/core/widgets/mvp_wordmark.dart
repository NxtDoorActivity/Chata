import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/mvp_colors.dart';

/// Text stand-in for the approved MVP logo: serif letters, oversized
/// central V, smaller M and P, tight spacing, cream gold on navy, flat.
///
/// The approved logo file was not available in this repository. Replace
/// this widget's body with the approved vector asset (assets/brand/) once
/// supplied; do not alter the mark itself. See DESIGN_SYSTEM.md.
class MvpWordmark extends StatelessWidget {
  const MvpWordmark({super.key, this.size = 48, this.color});

  /// Height of the central V in logical pixels.
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? MvpBrand.creamGold;
    TextStyle style(double s) => TextStyle(
      fontFamily: serifFamilyFallback.first,
      fontFamilyFallback: serifFamilyFallback,
      fontSize: s,
      height: 1,
      color: c,
      fontWeight: FontWeight.w500,
    );
    return Semantics(
      label: 'MVP',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text('M', style: style(size * 0.55)),
          Text('V', style: style(size)),
          Text('P', style: style(size * 0.55)),
        ],
      ),
    );
  }
}

/// The logo on its approved midnight navy field.
class MvpLogoTile extends StatelessWidget {
  const MvpLogoTile({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: MvpBrand.midnightNavy,
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      alignment: Alignment.center,
      padding: EdgeInsets.all(size * 0.16),
      child: FittedBox(child: MvpWordmark(size: size * 0.5)),
    );
  }
}
