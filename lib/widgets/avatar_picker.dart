import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/avatar_store.dart';
import 'mascot.dart';

/// Avatar kutusunun sığabildiği en büyük ve en küçük kenarı. Alt sınır
/// Material'ın 48 pt'lik dokunma hedefi; altına inilmez, onun yerine Wrap
/// devreye girip alt satıra taşar.
/// Avatar satırını testlerden bulmak için.
const Key avatarRowKey = Key('avatar-row');

const double _chipMaxSize = 54;
const double _chipMinSize = 48;
const double _chipSpacing = 8;

/// Avatarı değiştirmek için yatay seçim satırı.
class AvatarPicker extends StatelessWidget {
  /// Üstte "Avatarını seç" başlığı gösterilsin mi? (Ayarlar kartında kapalı.)
  final bool showTitle;

  const AvatarPicker({super.key, this.showTitle = true});

  @override
  Widget build(BuildContext context) {
    final store = AvatarStore.instance;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showTitle) ...[
          Text(
            'Avatarını seç',
            style: GoogleFonts.baloo2(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 10),
        ],
        ValueListenableBuilder<int>(
          valueListenable: store.selectedIndex,
          builder: (context, selected, _) => LayoutBuilder(
            builder: (context, constraints) {
              // Avatarlar tek satırda kalsın: sığdığı kadar büyük, gerekirse
              // dokunma hedefi alt sınırına (48) kadar küçülerek. 390 pt'lik
              // iPhone'da kutular tam boyda kalır, 360 pt'lik telefonlarda
              // birkaç piksel incelerek beşi yan yana tutar.
              final n = mascotSkins.length;
              final fit =
                  (constraints.maxWidth - (n - 1) * _chipSpacing) / n;
              final size = fit.clamp(_chipMinSize, _chipMaxSize);
              return Wrap(
                key: avatarRowKey,
                alignment: WrapAlignment.center,
                spacing: _chipSpacing,
                runSpacing: _chipSpacing,
                children: [
                  for (var i = 0; i < n; i++)
                    _AvatarChip(
                      skin: mascotSkins[i],
                      selected: i == selected,
                      size: size,
                      onTap: () => store.select(i),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AvatarChip extends StatelessWidget {
  final MascotSkin skin;
  final bool selected;
  final double size;
  final VoidCallback onTap;

  const _AvatarChip({
    required this.skin,
    required this.selected,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Kutu küçülürse içindeki maskot ve köşe yuvarlaklığı da aynı oranda
    // küçülsün; görünüm her boyda aynı kalır.
    final scale = size / _chipMaxSize;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: selected ? 0.18 : 0.06),
          borderRadius: BorderRadius.circular(16 * scale),
          border: Border.all(
            color: selected ? Colors.white : Colors.white24,
            width: selected ? 3 : 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: skin.headTop.withValues(alpha: 0.7),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: CustomPaint(
            size: Size(34 * scale, 34 * scale),
            painter: _MiniMascotPainter(skin: skin),
          ),
        ),
      ),
    );
  }
}

/// Seçici için hafif, animasyonsuz mini maskot kafası.
class _MiniMascotPainter extends CustomPainter {
  final MascotSkin skin;

  _MiniMascotPainter({required this.skin});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Anten.
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.08),
      w * 0.07,
      Paint()..color = skin.antenna,
    );

    // Kulaklar.
    final earPaint = Paint()..color = skin.ear;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.02, h * 0.42, w * 0.1, h * 0.24),
        Radius.circular(w * 0.05),
      ),
      earPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.88, h * 0.42, w * 0.1, h * 0.24),
        Radius.circular(w * 0.05),
      ),
      earPaint,
    );

    // Kafa.
    final headRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.2, w * 0.72, h * 0.7),
      Radius.circular(w * 0.26),
    );
    canvas.drawRRect(
      headRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [skin.headTop, skin.headBottom],
        ).createShader(headRect.outerRect),
    );

    // Yüz paneli + gözler.
    final faceRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.26, h * 0.36, w * 0.48, h * 0.34),
      Radius.circular(w * 0.14),
    );
    canvas.drawRRect(faceRect, Paint()..color = const Color(0xFF14102E));
    final eye = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.4, h * 0.52), w * 0.06, eye);
    canvas.drawCircle(Offset(w * 0.6, h * 0.52), w * 0.06, eye);
  }

  @override
  bool shouldRepaint(covariant _MiniMascotPainter oldDelegate) =>
      oldDelegate.skin.name != skin.name;
}
