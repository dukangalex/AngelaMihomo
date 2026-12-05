import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Glass material helpers (Apple-design batch 2, T526;
/// research items 2/3 — the Liquid Glass approximation).
///
/// The material is a backdrop sample — blur plus a
/// saturation lift — never a plain translucent fill:
/// surfaces built from it read as glass over the page
/// instead of as tinted plastic. The filter composition
/// and its parameters are the house recipe calibrated
/// in the batch-2 samples (blur sigma 13, saturation
/// ×1.35); call sites pick a sigma for their area
/// (small floating pieces can afford a touch more).
///
/// Area discipline (fusion spec, material table): glass
/// belongs on small floating pieces — the capsule tab
/// bar, the power (start) button, the long-press preview —
/// plus the ribbon band face, whose clip follows the
/// geometry's own band-face paths. Content surfaces
/// (cards, sheets) keep the translucent fill tokens;
/// the app never paves whole screens with backdrop
/// filters.
///
/// Colours are never baked into this file: every glass
/// surface takes its tint from the ambient semantic /
/// zodiac tokens at build time, so a constellation
/// theme switch propagates to the glass faces in the
/// same frame as everywhere else (audit D9).

/// The saturation matrix of the glass recipe: raises
/// colour saturation by [s] around the Rec. 601 luma
/// weights (the same weights the batch-2 sample
/// calibration used).
List<double> glassSaturationMatrix(double s) {
  const lumR = 0.213, lumG = 0.715, lumB = 0.072;
  return <double>[
    lumR + (1 - lumR) * s, lumG - lumG * s, lumB - lumB * s, 0, 0,
    lumR - lumR * s, lumG + (1 - lumG) * s, lumB - lumB * s, 0, 0,
    lumR - lumR * s, lumG - lumG * s, lumB + (1 - lumB) * s, 0, 0,
    0, 0, 0, 1, 0,
  ];
}

/// The shared glass filter: blur composed over the
/// saturation lift (the saturation applies to the
/// sampled backdrop before it is blurred, matching the
/// calibrated sample pipeline).
ImageFilter glassFilter({double sigma = 13, double saturation = 1.35}) {
  return ImageFilter.compose(
    outer: ImageFilter.blur(
      sigmaX: sigma,
      sigmaY: sigma,
      tileMode: TileMode.clamp,
    ),
    inner: ColorFilter.matrix(glassSaturationMatrix(saturation)),
  );
}

/// One glass surface: [child] clipped to [borderRadius]
/// over a backdrop sample, with a token-sourced [tint]
/// laid over the sample and an optional token-sourced
/// [borderColor] hairline. The caller supplies every
/// colour from the ambient theme; this widget owns only
/// the material mechanics.
class GlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final Color tint;
  final Color? borderColor;
  final double sigma;

  const GlassSurface({
    super.key,
    required this.child,
    required this.borderRadius,
    required this.tint,
    this.borderColor,
    this.sigma = 13,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: glassFilter(sigma: sigma),
        child: Container(
          decoration: BoxDecoration(
            color: tint,
            borderRadius: borderRadius,
            border: borderColor == null
                ? null
                : Border.all(color: borderColor!, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
