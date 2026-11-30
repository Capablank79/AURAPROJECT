class CenteringRect {
  const CenteringRect({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;

  CenteringRect copyWith({
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    return CenteringRect(
      left: left ?? this.left,
      top: top ?? this.top,
      right: right ?? this.right,
      bottom: bottom ?? this.bottom,
    );
  }
}

enum PsaGradeTier { psa10, psa9, psa8, psa7OrLower }

enum BgsGradeTier { bgs10Black, bgs10Pristine, bgs95GemMint, bgs9, bgs85OrLower }

class CenteringResult {
  const CenteringResult({
    required this.leftPercent,
    required this.rightPercent,
    required this.topPercent,
    required this.bottomPercent,
    required this.psaTier,
    required this.bgsTier,
  });

  final int leftPercent;
  final int rightPercent;
  final int topPercent;
  final int bottomPercent;
  final PsaGradeTier psaTier;
  final BgsGradeTier bgsTier;

  int get worstAxisPercent {
    final hMax = leftPercent > rightPercent ? leftPercent : rightPercent;
    final vMax = topPercent > bottomPercent ? topPercent : bottomPercent;
    return hMax > vMax ? hMax : vMax;
  }

  int get bestAxisMinorPercent => 100 - worstAxisPercent;
}

abstract final class CenteringCalculator {
  static CenteringResult calculate({
    required CenteringRect outerRect,
    required CenteringRect innerRect,
  }) {
    final leftThickness = (innerRect.left - outerRect.left).clamp(0.0001, 1.0);
    final rightThickness = (outerRect.right - innerRect.right).clamp(
      0.0001,
      1.0,
    );
    final hTotal = leftThickness + rightThickness;
    final leftPct = ((leftThickness / hTotal) * 100).round().clamp(1, 99);
    final rightPct = 100 - leftPct;

    final topThickness = (innerRect.top - outerRect.top).clamp(0.0001, 1.0);
    final bottomThickness = (outerRect.bottom - innerRect.bottom).clamp(
      0.0001,
      1.0,
    );
    final vTotal = topThickness + bottomThickness;
    final topPct = ((topThickness / vTotal) * 100).round().clamp(1, 99);
    final bottomPct = 100 - topPct;

    final hMax = leftPct > rightPct ? leftPct : rightPct;
    final vMax = topPct > bottomPct ? topPct : bottomPct;
    final worstMax = hMax > vMax ? hMax : vMax;

    final psaTier = _evaluatePsa(worstMax);
    final bgsTier = _evaluateBgs(worstMax);

    return CenteringResult(
      leftPercent: leftPct,
      rightPercent: rightPct,
      topPercent: topPct,
      bottomPercent: bottomPct,
      psaTier: psaTier,
      bgsTier: bgsTier,
    );
  }

  static PsaGradeTier _evaluatePsa(int worstMax) {
    if (worstMax <= 55) {
      return PsaGradeTier.psa10;
    }
    if (worstMax <= 60) {
      return PsaGradeTier.psa9;
    }
    if (worstMax <= 65) {
      return PsaGradeTier.psa8;
    }
    return PsaGradeTier.psa7OrLower;
  }

  static BgsGradeTier _evaluateBgs(int worstMax) {
    if (worstMax == 50) {
      return BgsGradeTier.bgs10Black;
    }
    if (worstMax <= 52) {
      return BgsGradeTier.bgs10Pristine;
    }
    if (worstMax <= 55) {
      return BgsGradeTier.bgs95GemMint;
    }
    if (worstMax <= 60) {
      return BgsGradeTier.bgs9;
    }
    return BgsGradeTier.bgs85OrLower;
  }
}
