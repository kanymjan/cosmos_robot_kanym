import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cosmos_robot_kanym/robot.dart';

// ═══════════════════════════════════════════════════════════
//  ATTACK DATA
// ═══════════════════════════════════════════════════════════
enum AtkType {
  none, blackHole, lightning, ice, gravity, meteor, shockwave, plasma, comet
}

class AtkData {
  final AtkType type;
  final String icon;
  final String name;
  final String sound;
  final Color explColor;
  const AtkData(this.type, this.icon, this.name, this.sound, this.explColor);
}

const List<AtkData> kAtkS = [
  AtkData(AtkType.blackHole, '⚫', 'ЧЁРНАЯ ДЫРА', 'blackhole.wav',  Color(0xFF9944FF)),
  AtkData(AtkType.lightning, '⚡', 'МОЛНИЯ',       'lightning.wav', Color(0xFF44AAFF)),
  AtkData(AtkType.ice,       '❄️', 'ЛЕДЯНОЙ ЛУЧ', 'ice.wav',       Color(0xFF88EEFF)),
  AtkData(AtkType.gravity,   '🌀', 'ГРАВИУДАР',   'gravity.wav',   Color(0xFF44FFCC)),
];
const List<AtkData> kAtkU = [
  AtkData(AtkType.meteor,    '🔥', 'МЕТЕОР',       'meteor.wav',    Color(0xFFFF6600)),
  AtkData(AtkType.shockwave, '💥', 'ВЗРЫВ',        'explosion.wav', Color(0xFFFFAA00)),
  AtkData(AtkType.plasma,    '🌸', 'ПЛАЗМА',       'plasma.wav',    Color(0xFFFF55BB)),
  AtkData(AtkType.comet,     '☄️', 'КОМЕТА',       'comet.wav',     Color(0xFF88AAFF)),
];

const List<String> kSpeechS = [
  'ТЫ УМРЁШЬ!', 'НЕТ ПОЩАДЫ!', 'КОНЕЦ БЛИЗОК!', 'УНИЧТОЖУ!', 'ЭТО БОЛЬНО?'
];
const List<String> kSpeechU = [
  'СДАВАЙСЯ!', 'НИЧТО НЕ СПАСЁТ!', 'ЖАЛКИЙ РОБОТ!', 'ГОТОВЬСЯ!', 'БОИШЬСЯ?'
];

// ═══════════════════════════════════════════════════════════
//  RANDOM EVENTS
// ═══════════════════════════════════════════════════════════
enum GameEvent { meteorRain, shield, doubleHit, heal }

class EventData {
  final GameEvent type;
  final String text;
  const EventData(this.type, this.text);
}

const List<EventData> kEvents = [
  EventData(GameEvent.meteorRain, '☄️ МЕТЕОРИТНЫЙ ДОЖДЬ!'),
  EventData(GameEvent.shield,     '🛡️ ЩИТОВАЯ ЗОНА!'),
  EventData(GameEvent.doubleHit,  '⚡ ДВОЙНОЙ УРОН!'),
  EventData(GameEvent.heal,       '❤️ ВОССТАНОВЛЕНИЕ!'),
];

// ═══════════════════════════════════════════════════════════
//  PAINTERS
// ═══════════════════════════════════════════════════════════
class BlackHolePainter extends CustomPainter {
  final double p;
  final bool tr;
  BlackHolePainter(this.p, this.tr);
  @override
  void paint(Canvas c, Size s) {
    final cx = s.width * (tr ? p : 1 - p);
    final cy = s.height / 2;
    final r = 20 + 6 * sin(p * pi);
    for (int i = 0; i < 4; i++) {
      c.save();
      c.translate(cx, cy);
      c.rotate((p * pi * 10 + i * pi / 2) * 0.12);
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 4, height: r * 0.9),
        Paint()
          ..color = HSVColor.fromAHSV(0.7 - i * 0.12, 270 + i * 15.0, 0.9, 1).toColor()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0 - i * 0.4
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      c.restore();
    }
    c.drawCircle(Offset(cx, cy), r * 0.6, Paint()..color = Colors.black);
    c.drawCircle(
      Offset(cx, cy), r,
      Paint()
        ..color = const Color(0x55AA44FF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    c.drawPath(
      Path()..moveTo(tr ? 0 : s.width, cy)..lineTo(cx, cy),
      Paint()
        ..color = const Color(0x33AA44FF)
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }
  @override
  bool shouldRepaint(BlackHolePainter o) => o.p != p;
}

class LightningPainter extends CustomPainter {
  final double p;
  final bool tr;
  LightningPainter(this.p, this.tr);
  void _bolt(Canvas c, double x1, double y1, double x2, double y2, int d, Paint pt, Paint gl) {
    if (d == 0 || (x2 - x1).abs() < 5) {
      final path = Path()..moveTo(x1, y1)..lineTo(x2, y2);
      c.drawPath(path, gl);
      c.drawPath(path, pt);
      return;
    }
    final seed = ((x1 * 7 + y1 * 13 + d * 31) % 100) / 100;
    final mx = (x1 + x2) / 2 + (seed - 0.5) * 28;
    final my = (y1 + y2) / 2 + ((seed * 1.7) % 1 - 0.5) * 28;
    _bolt(c, x1, y1, mx, my, d - 1, pt, gl);
    _bolt(c, mx, my, x2, y2, d - 1, pt, gl);
  }
  @override
  void paint(Canvas c, Size s) {
    if (p <= 0) return;
    final sx = tr ? 0.0 : s.width;
    final ex = tr ? s.width * p : s.width * (1 - p);
    final cy = s.height / 2;
    final pt = Paint()
      ..color = const Color(0xFFCCEEFF)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    final gl = Paint()
      ..color = const Color(0x6644AAFF)
      ..strokeWidth = 9
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    _bolt(c, sx, cy, ex, cy, 5, pt, gl);
    _bolt(c, sx, cy - 5, ex, cy - 5, 4, pt, gl);
    if (p > 0.75) {
      c.drawCircle(
        Offset(ex, cy), 22 * (p - 0.75) * 4,
        Paint()
          ..color = const Color(0xAA88DDFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );
    }
  }
  @override
  bool shouldRepaint(LightningPainter o) => o.p != p;
}

class IcePainter extends CustomPainter {
  final double p;
  final bool tr;
  IcePainter(this.p, this.tr);
  @override
  void paint(Canvas c, Size s) {
    if (p <= 0) return;
    final sx = tr ? 0.0 : s.width;
    final ex = tr ? s.width * p : s.width * (1 - p);
    final cy = s.height / 2;
    final path = Path();
    for (int i = 0; i <= 30; i++) {
      final t = i / 30.0;
      final x = sx + (ex - sx) * t;
      final y = cy + sin(t * pi * 6 + p * pi * 4) * 13 * p;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    for (final wd in [14.0, 8.0, 4.0]) {
      c.drawPath(
        path,
        Paint()
          ..color = wd > 10
              ? const Color(0x3388DDFF)
              : wd > 6
              ? const Color(0x7766CCFF)
              : const Color(0xFFAAEEFF)
          ..strokeWidth = wd
          ..style = PaintingStyle.stroke
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, wd * 0.5),
      );
    }
    if (p > 0.72) {
      c.drawCircle(
        Offset(ex, cy), 26 * (p - 0.72) / 0.28,
        Paint()
          ..color = const Color(0x9988EEFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      );
    }
  }
  @override
  bool shouldRepaint(IcePainter o) => o.p != p;
}

class GravityPainter extends CustomPainter {
  final double p;
  final bool tr;
  GravityPainter(this.p, this.tr);
  @override
  void paint(Canvas c, Size s) {
    final cx = s.width * (tr ? p : 1 - p);
    final cy = s.height / 2;
    for (int i = 4; i >= 1; i--) {
      final f = i / 4.0;
      final r = 50.0 * f * p;
      final w = sin(p * pi * 3 + f * pi) * 10;
      c.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: r * 2 + w, height: r * 1.1 - w * 0.3),
        Paint()
          ..color = HSVColor.fromAHSV(0.5 * f, 180 + f * 60, 0.9, 1).toColor()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
    c.drawPath(
      Path()..moveTo(tr ? 0 : s.width, cy)..lineTo(cx, cy),
      Paint()
        ..color = const Color(0x2244FFCC)
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
  }
  @override
  bool shouldRepaint(GravityPainter o) => o.p != p;
}

class MeteorPainter extends CustomPainter {
  final double p;
  final bool tr;
  MeteorPainter(this.p, this.tr);
  @override
  void paint(Canvas c, Size s) {
    final cx = s.width * (tr ? p : 1 - p);
    final cy = s.height / 2;
    final dir = tr ? -1.0 : 1.0;
    for (int i = 20; i >= 0; i--) {
      final t = i / 20.0;
      c.drawCircle(
        Offset(cx + dir * t * 90, cy + t * 14 * sin(t * pi)),
        (22 * (1 - t) + 3).clamp(1.0, 25.0),
        Paint()
          ..color = Color.lerp(const Color(0xFFFFEE00), const Color(0xFFFF2200), t)!
              .withValues(alpha: (1 - t) * 0.85)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    c.drawCircle(Offset(cx, cy), 17, Paint()..color = const Color(0xFF886644));
    c.drawCircle(
      Offset(cx, cy), 22,
      Paint()
        ..color = const Color(0xBBFF6600)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
  }
  @override
  bool shouldRepaint(MeteorPainter o) => o.p != p;
}

class ShockwavePainter extends CustomPainter {
  final double p;
  final bool tr;
  ShockwavePainter(this.p, this.tr);
  @override
  void paint(Canvas c, Size s) {
    final cx = s.width * (tr ? p : 1 - p);
    final cy = s.height / 2;
    for (int i = 0; i < 3; i++) {
      final ph = (p - i * 0.15).clamp(0.0, 1.0);
      if (ph <= 0) continue;
      c.drawCircle(
        Offset(cx, cy), 38 * ph,
        Paint()
          ..color = Colors.orangeAccent.withValues(alpha: (1 - ph) * 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7 * (1 - ph)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }
    c.drawCircle(
      Offset(cx, cy), 16 * (1 - p * 0.5),
      Paint()
        ..color = Color.lerp(Colors.white, const Color(0xFFFF8800), p)!
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    c.drawPath(
      Path()..moveTo(tr ? 0 : s.width, cy)..lineTo(cx, cy),
      Paint()
        ..color = const Color(0x33FF8800)
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
  }
  @override
  bool shouldRepaint(ShockwavePainter o) => o.p != p;
}

class PlasmaPainter extends CustomPainter {
  final double p;
  final bool tr;
  PlasmaPainter(this.p, this.tr);
  @override
  void paint(Canvas c, Size s) {
    if (p <= 0) return;
    final sx = tr ? 0.0 : s.width;
    final ex = tr ? s.width * p : s.width * (1 - p);
    final cy = s.height / 2;
    for (final wd in [20.0, 11.0, 5.0]) {
      c.drawLine(
        Offset(sx, cy), Offset(ex, cy),
        Paint()
          ..color = wd > 14
              ? const Color(0x44FF88CC)
              : wd > 8
              ? const Color(0x88FF55BB)
              : const Color(0xFFFFBBEE)
          ..strokeWidth = wd
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, wd * 0.65),
      );
    }
    if (p > 0.72) {
      c.drawCircle(
        Offset(ex, cy), 28 * (p - 0.72) / 0.28,
        Paint()
          ..color = const Color(0x99FF88FF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      );
    }
  }
  @override
  bool shouldRepaint(PlasmaPainter o) => o.p != p;
}

class CometPainter extends CustomPainter {
  final double p;
  final bool tr;
  CometPainter(this.p, this.tr);
  @override
  void paint(Canvas c, Size s) {
    final cx = s.width * (tr ? p : 1 - p);
    final cy = s.height / 2;
    final dir = tr ? -1.0 : 1.0;
    for (int i = 28; i >= 0; i--) {
      final t = i / 28.0;
      final col = t < 0.3
          ? Color.lerp(Colors.white, const Color(0xFFFFFF00), t / 0.3)!
          : Color.lerp(const Color(0xFFFF8800), const Color(0xFF333333), (t - 0.3) / 0.7)!;
      c.drawCircle(
        Offset(cx + dir * t * 110, cy + sin(t * pi * 2) * 8),
        (26 * (1 - t) + 2).clamp(1.0, 28.0),
        Paint()
          ..color = col.withValues(alpha: (1 - t) * 0.8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }
    c.drawCircle(Offset(cx, cy), 15, Paint()..color = const Color(0xFF6688AA));
    c.drawCircle(
      Offset(cx, cy), 19,
      Paint()
        ..color = const Color(0x88AADDFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
  }
  @override
  bool shouldRepaint(CometPainter o) => o.p != p;
}

class ExplosionPainter extends CustomPainter {
  final double p;
  final Color color;
  ExplosionPainter(this.p, this.color);
  @override
  void paint(Canvas c, Size s) {
    final cx = s.width / 2;
    final cy = s.height / 2;
    final maxR = s.shortestSide * 0.46;
    final r = maxR * p;
    final fade = 1 - p;
    c.drawCircle(
      Offset(cx, cy), r,
      Paint()
        ..color = color.withValues(alpha: fade * 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13 * fade
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    final rnd = Random(13);
    for (int i = 0; i < 18; i++) {
      final a = i * pi * 2 / 18 + rnd.nextDouble() * 0.3;
      final dist = r * (0.5 + rnd.nextDouble() * 0.55);
      c.drawCircle(
        Offset(cx + cos(a) * dist, cy + sin(a) * dist),
        (5 + rnd.nextDouble() * 8) * fade,
        Paint()
          ..color = Color.lerp(Colors.white, color, rnd.nextDouble())!
              .withValues(alpha: fade)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    if (p < 0.35) {
      final f = 1 - p / 0.35;
      c.drawCircle(
        Offset(cx, cy), maxR * 0.38 * f,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.8 * f)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
  }
  @override
  bool shouldRepaint(ExplosionPainter o) => o.p != p;
}

class ConfettiPainter extends CustomPainter {
  final double p;
  final List<ConfettiPiece> pieces;
  ConfettiPainter(this.p, this.pieces);
  @override
  void paint(Canvas c, Size s) {
    for (final pc in pieces) {
      final y = (pc.sy + p * pc.speed) * s.height;
      if (y > s.height + 20) continue;
      c.save();
      c.translate(pc.x * s.width, y);
      c.rotate(pc.rot + p * pc.rotSpeed);
      c.drawRect(
        Rect.fromCenter(center: Offset.zero, width: pc.w, height: pc.h),
        Paint()..color = pc.color.withValues(alpha: 1 - p * 0.4),
      );
      c.restore();
    }
  }
  @override
  bool shouldRepaint(ConfettiPainter o) => o.p != p;
}

class ConfettiPiece {
  final double x, sy, speed, rot, rotSpeed, w, h;
  final Color color;
  static const _cols = [
    Colors.yellow, Colors.pink, Colors.cyanAccent,
    Colors.orange, Colors.greenAccent, Colors.purpleAccent, Colors.white,
  ];
  ConfettiPiece(Random r)
      : x = r.nextDouble(),
        sy = -r.nextDouble() * 0.5,
        speed = 0.5 + r.nextDouble() * 0.9,
        rot = r.nextDouble() * pi,
        rotSpeed = (r.nextDouble() - 0.5) * 10,
        w = 6 + r.nextDouble() * 10,
        h = 4 + r.nextDouble() * 6,
        color = _cols[r.nextInt(_cols.length)];
}

class FireEffectPainter extends CustomPainter {
  final double p;
  final Color color;
  final double tick;
  FireEffectPainter(this.p, this.color, this.tick);
  @override
  void paint(Canvas c, Size s) {
    final rnd = Random((tick * 10).toInt());
    for (int i = 0; i < 12; i++) {
      final x = rnd.nextDouble() * s.width;
      final baseY = s.height * (0.3 + rnd.nextDouble() * 0.7);
      final h2 = 20 + rnd.nextDouble() * 40;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(x, baseY - h2 / 2),
          width: 12 + rnd.nextDouble() * 10,
          height: h2,
        ),
        Paint()
          ..color = color.withValues(alpha: p * (0.4 + rnd.nextDouble() * 0.5))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
  }
  @override
  bool shouldRepaint(FireEffectPainter o) => o.tick != tick || o.p != p;
}

// ═══════════════════════════════════════════════════════════
//  HP BAR
// ═══════════════════════════════════════════════════════════
class HpBar extends StatelessWidget {
  final int current;
  final int max;
  final Color color;
  final bool reversed;
  const HpBar({
    super.key,
    required this.current,
    required this.max,
    required this.color,
    this.reversed = false,
  });
  @override
  Widget build(BuildContext context) {
    final pct = max > 0 ? (current / max).clamp(0.0, 1.0) : 0.0;
    final bc = pct > 0.5 ? color : pct > 0.25 ? Colors.orange : Colors.redAccent;
    return Stack(children: [
      Container(
        height: 7,
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      FractionallySizedBox(
        widthFactor: pct,
        alignment: reversed ? Alignment.centerRight : Alignment.centerLeft,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 7,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: LinearGradient(
              colors: [bc.withValues(alpha: 0.5), bc],
              begin: reversed ? Alignment.centerRight : Alignment.centerLeft,
              end: reversed ? Alignment.centerLeft : Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(color: bc.withValues(alpha: 0.7), blurRadius: 7),
            ],
          ),
        ),
      ),
    ]);
  }
}

// ═══════════════════════════════════════════════════════════
//  HOME PAGE
// ═══════════════════════════════════════════════════════════
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final AudioPlayer _sfx   = AudioPlayer();
  final AudioPlayer _voice = AudioPlayer();
  final Random _rnd = Random();

  late Robot superscream, ultratron;
  int _maxS = 1, _maxU = 1;
  int _winsS = 0, _winsU = 0;
  int _lvlS = 1, _lvlU = 1;
  int _atkPwrS = 10, _atkPwrU = 10;

  bool _started = false;
  bool _over = false;
  bool _busy = false;
  bool _uVisible = true;
  String _winnerText = '';
  int _idxS = 0, _idxU = 0;

  bool _shieldS = false, _shieldU = false, _doubleNext = false;
  int _comboCount = 0, _maxCombo = 0, _totalAtk = 0, _totalDmg = 0;

  bool _fireOnS = false, _fireOnU = false;
  bool _iceOnS  = false, _iceOnU  = false;
  bool _dieS    = false, _dieU    = false;
  String _speechS = '', _speechU = '';
  bool _showSpeechS = false, _showSpeechU = false;

  String _eventText = '';
  bool _showEvent = false;
  Timer? _eventTimer;

  AtkType _atk = AtkType.none;
  bool _goRight = true;
  bool _explL = false, _explR = false;
  Color _explColor = Colors.orangeAccent;

  bool _slowmo = false;
  Offset _shakeOffset = Offset.zero;
  Timer? _screenShakeTimer;
  int _screenShakeTick = 0;

  late AnimationController _atkCtrl;
  late AnimationController _explCtrl;
  late AnimationController _shakeCtrlS;
  late AnimationController _shakeCtrlU;
  late AnimationController _confCtrl;
  late AnimationController _floatCtrl;
  late AnimationController _dieCtrlS;
  late AnimationController _dieCtrlU;
  late AnimationController _fireCtrl;
  late List<ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    _initRobots();

    _atkCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 680),
    )..addStatusListener((st) {
      if (st == AnimationStatus.completed) {
        setState(() => _atk = AtkType.none);
      }
    });

    _explCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 580),
    )..addStatusListener((st) {
      if (st == AnimationStatus.completed) {
        setState(() {
          _explL = false;
          _explR = false;
          _busy  = false;
        });
      }
    });

    _shakeCtrlS = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 360),
    );
    _shakeCtrlU = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 360),
    );
    _confCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3000),
    );
    _floatCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _dieCtrlS = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900),
    );
    _dieCtrlU = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900),
    );
    _fireCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 200),
    )..repeat();

    _pieces = List.generate(70, (_) => ConfettiPiece(_rnd));
  }

  @override
  void dispose() {
    _atkCtrl.dispose();
    _explCtrl.dispose();
    _shakeCtrlS.dispose();
    _shakeCtrlU.dispose();
    _confCtrl.dispose();
    _floatCtrl.dispose();
    _dieCtrlS.dispose();
    _dieCtrlU.dispose();
    _fireCtrl.dispose();
    _eventTimer?.cancel();
    _screenShakeTimer?.cancel();
    _sfx.dispose();
    _voice.dispose();
    super.dispose();
  }

  // ── Init ─────────────────────────────────────────────────
  void _initRobots() {
    _lvlS = _rnd.nextInt(5) + 1;
    _lvlU = _rnd.nextInt(5) + 1;
    final hpS = _rnd.nextInt(4000) + 1500 + _lvlS * 300;
    final hpU = _rnd.nextInt(4000) + 1500 + _lvlU * 300;
    superscream = Robot(
      name: 'Суперскрим',
      energy: hpS,
      lasers: _rnd.nextInt(50) + 10 + _lvlS * 5,
    );
    ultratron = Robot(
      name: 'Ультратрон',
      energy: hpU,
      lasers: _rnd.nextInt(50) + 10 + _lvlU * 5,
    );
    _maxS = hpS;
    _maxU = hpU;
    _atkPwrS = superscream.lasers;
    _atkPwrU = ultratron.lasers;
    _over = false;
    _winnerText = '';
    _shieldS = false;
    _shieldU = false;
    _doubleNext = false;
    _comboCount = 0;
    _maxCombo   = 0;
    _totalAtk   = 0;
    _totalDmg   = 0;
    _fireOnS = false;
    _fireOnU = false;
    _iceOnS  = false;
    _iceOnU  = false;
    _dieS    = false;
    _dieU    = false;
    _showSpeechS = false;
    _showSpeechU = false;
    _showEvent   = false;
  }

  // ── Voices ───────────────────────────────────────────────
  Future<void> _playIntroVoices() async {
    await Future.delayed(const Duration(milliseconds: 400));
    try { await _voice.play(AssetSource('sounds/voice_superscream.wav')); } catch (_) {}
    await Future.delayed(const Duration(milliseconds: 1500));
    try { await _voice.play(AssetSource('sounds/voice_ultratron.wav')); } catch (_) {}
  }

  // ── Random events ─────────────────────────────────────────
  void _scheduleEvent() {
    _eventTimer?.cancel();
    _eventTimer = Timer(
      Duration(seconds: _rnd.nextInt(8) + 8),
          () {
        if (!_started || _over || !mounted) return;
        final ev = kEvents[_rnd.nextInt(kEvents.length)];
        _showEventBanner(ev.text);
        _triggerEvent(ev);
        _scheduleEvent();
      },
    );
  }

  void _showEventBanner(String text) {
    setState(() {
      _eventText = text;
      _showEvent = true;
    });
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _showEvent = false);
    });
  }

  void _triggerEvent(EventData ev) {
    switch (ev.type) {
      case GameEvent.meteorRain:
        _doMeteorRain();
        break;
      case GameEvent.shield:
        setState(() {
          if (_rnd.nextBool()) {
            _shieldS = true;
          } else {
            _shieldU = true;
          }
        });
        break;
      case GameEvent.doubleHit:
        setState(() => _doubleNext = true);
        break;
      case GameEvent.heal:
        setState(() {
          final healS = superscream.energy < ultratron.energy;
          final amt = _rnd.nextInt(300) + 200;
          if (healS) {
            superscream.energy = (superscream.energy + amt).clamp(0, _maxS);
          } else {
            ultratron.energy = (ultratron.energy + amt).clamp(0, _maxU);
          }
        });
        break;
    }
  }

  void _doMeteorRain() {
    int hits = 0;
    void doHit() {
      if (!mounted || hits >= 3) return;
      setState(() {
        final dmg = _rnd.nextInt(80) + 50;
        if (_rnd.nextBool()) {
          superscream.energy = max(0, superscream.energy - dmg);
          _explL = true;
        } else {
          ultratron.energy = max(0, ultratron.energy - dmg);
          _explR = true;
        }
        _explColor = const Color(0xFFFF6600);
      });
      _explCtrl.forward(from: 0);
      hits++;
      Future.delayed(const Duration(milliseconds: 450), doHit);
    }
    doHit();
  }

  // ── Screen shake ──────────────────────────────────────────
  void _triggerScreenShake() {
    _screenShakeTick = 0;
    _screenShakeTimer?.cancel();
    _screenShakeTimer = Timer.periodic(
      const Duration(milliseconds: 30),
          (t) {
        if (!mounted) { t.cancel(); return; }
        _screenShakeTick++;
        if (_screenShakeTick > 11) {
          t.cancel();
          setState(() => _shakeOffset = Offset.zero);
          return;
        }
        final ratio = 1 - _screenShakeTick / 11;
        final dx = (_rnd.nextDouble() - 0.5) * 14 * ratio;
        final dy = (_rnd.nextDouble() - 0.5) * 10 * ratio;
        setState(() => _shakeOffset = Offset(dx, dy));
      },
    );
  }

  // ── Speech ────────────────────────────────────────────────
  void _showSpeech(bool isS) {
    if (_rnd.nextDouble() > 0.4) return;
    final phrases = isS ? kSpeechS : kSpeechU;
    final txt = phrases[_rnd.nextInt(phrases.length)];
    setState(() {
      if (isS) {
        _speechS = txt;
        _showSpeechS = true;
      } else {
        _speechU = txt;
        _showSpeechU = true;
      }
    });
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        setState(() {
          if (isS) {
            _showSpeechS = false;
          } else {
            _showSpeechU = false;
          }
        });
      }
    });
  }

  // ── Visual effect on robot ────────────────────────────────
  void _applyVisualEffect(bool toS, AtkType atk) {
    final isFire = atk == AtkType.meteor || atk == AtkType.shockwave || atk == AtkType.plasma;
    final isIce  = atk == AtkType.ice;
    setState(() {
      if (toS) { _fireOnS = isFire; _iceOnS = isIce; }
      else      { _fireOnU = isFire; _iceOnU = isIce; }
    });
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        setState(() {
          if (toS) { _fireOnS = false; _iceOnS = false; }
          else      { _fireOnU = false; _iceOnU = false; }
        });
      }
    });
  }

  // ── Slow motion ───────────────────────────────────────────
  void _triggerSlowmo() {
    setState(() => _slowmo = true);
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) setState(() => _slowmo = false);
    });
  }

  // ── Rage multiplier ───────────────────────────────────────
  double _rageMultiplier(bool isSuper) {
    final hp    = isSuper ? superscream.energy : ultratron.energy;
    final maxHp = isSuper ? _maxS : _maxU;
    return 1.0 + (1 - hp / maxHp) * 0.9;
  }

  // ── FIRE ──────────────────────────────────────────────────
  void _fire(AtkData d, bool isSuper) {
    if (_busy || _over) return;
    _busy = true;
    _totalAtk++;

    setState(() {
      final rage = _rageMultiplier(isSuper);
      var dmg = (200 * rage).round();
      if (_doubleNext) {
        dmg *= 2;
        _doubleNext = false;
        _showEventBanner('⚡ ДВОЙНОЙ УРОН СРАБОТАЛ!');
      }
      _totalDmg += dmg;

      if (isSuper && _shieldU) { _shieldU = false; dmg = 0; }
      if (!isSuper && _shieldS) { _shieldS = false; dmg = 0; }

      if (isSuper) {
        ultratron.energy   = max(0, ultratron.energy   - dmg);
        superscream.energy = max(0, superscream.energy - _atkPwrS);
      } else {
        superscream.energy = max(0, superscream.energy - dmg);
        ultratron.energy   = max(0, ultratron.energy   - _atkPwrU);
      }

      _comboCount++;
      if (_comboCount > _maxCombo) _maxCombo = _comboCount;

      _atk     = d.type;
      _goRight = isSuper;
      _explColor = d.explColor;
    });

    if (_rageMultiplier(isSuper) > 1.4) _triggerScreenShake();

    try { _sfx.stop(); _sfx.play(AssetSource('sounds/${d.sound}')); } catch (_) {}

    _showSpeech(isSuper);
    _atkCtrl.forward(from: 0);

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        if (isSuper) _explR = true;
        else         _explL = true;
      });
      if (isSuper) _shakeCtrlU.forward(from: 0);
      else         _shakeCtrlS.forward(from: 0);
      _explCtrl.forward(from: 0);
      _applyVisualEffect(!isSuper, d.type);
      _triggerScreenShake();
      HapticFeedback.heavyImpact();
    });

    Future.delayed(const Duration(milliseconds: 750), () {
      if (mounted) _checkAlive();
    });
  }

  void _checkAlive() {
    if (superscream.energy <= 0 || ultratron.energy <= 0) {
      _gameOver();
    }
  }

  void _gameOver() {
    _triggerSlowmo();
    final sw = superscream.energy > 0;
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        if (sw) _winsS++; else _winsU++;
        _over       = true;
        _started    = false;
        _winnerText = sw ? '🏆 Суперскрим победил!' : '🏆 Ультратрон победил!';
        if (sw) _dieU = true;
        else    _dieS = true;
      });
      if (sw) _dieCtrlU.forward(from: 0);
      else    _dieCtrlS.forward(from: 0);
      _confCtrl.forward(from: 0);
      _eventTimer?.cancel();
      try { _sfx.play(AssetSource('sounds/victory.wav')); } catch (_) {}
    });
  }

  void _restart() {
    setState(() {
      _initRobots();
      _started  = false;
      _uVisible = true;
      _atk      = AtkType.none;
      _explL    = false;
      _explR    = false;
      _busy     = false;
      _dieS     = false;
      _dieU     = false;
      _slowmo   = false;
      _shakeOffset = Offset.zero;
    });
    _confCtrl.reset();
    _dieCtrlS.reset();
    _dieCtrlU.reset();
  }

  void _hideU() {
    if (_busy || _over) return;
    setState(() => _uVisible = false);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _uVisible = true);
    });
  }

  // ═══════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.of(context).size;
    return Scaffold(
      body: Transform.translate(
        offset: _shakeOffset,
        child: Stack(children: [
          Positioned.fill(
            child: Image.asset('assets/images/background.jpg', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.5)),
          ),
          SafeArea(
            child: Stack(children: [
              // Confetti
              if (_over)
                AnimatedBuilder(
                  animation: _confCtrl,
                  builder: (_, __) => CustomPaint(
                    painter: ConfettiPainter(_confCtrl.value, _pieces),
                    size: sz,
                  ),
                ),

              // Robots
              _buildRobot(sz.width, left: true),
              if (_uVisible) _buildRobot(sz.width, left: false),

              // Projectile
              if (_atk != AtkType.none)
                Positioned(
                  left: 0, right: 0, top: 50, height: 130,
                  child: AnimatedBuilder(
                    animation: _atkCtrl,
                    builder: (_, __) => CustomPaint(
                      painter: _getPainter(_atkCtrl.value),
                    ),
                  ),
                ),

              // Explosions
              if (_explL)
                Positioned(
                  left: 0, top: 8, width: 160, height: 165,
                  child: AnimatedBuilder(
                    animation: _explCtrl,
                    builder: (_, __) => CustomPaint(
                      painter: ExplosionPainter(_explCtrl.value, _explColor),
                    ),
                  ),
                ),
              if (_explR)
                Positioned(
                  right: 0, top: 8, width: 160, height: 165,
                  child: AnimatedBuilder(
                    animation: _explCtrl,
                    builder: (_, __) => CustomPaint(
                      painter: ExplosionPainter(_explCtrl.value, _explColor),
                    ),
                  ),
                ),

              // Slowmo vignette
              if (_slowmo)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 1.4,
                        colors: [
                          Colors.transparent,
                          Colors.blue.withValues(alpha: 0.18),
                        ],
                      ),
                    ),
                  ),
                ),

              // Event banner
              if (_showEvent) _buildEventBanner(),

              // Combo badge
              if (_comboCount >= 3) _buildComboBadge(),

              // Main UI
              Positioned(top: 250, left: 0, right: 0, child: _buildUI()),
            ]),
          ),
        ]),
      ),
    );
  }

  // ── Robot widget ──────────────────────────────────────────
  Widget _buildRobot(double sw, {required bool left}) {
    final isDying   = left ? _dieS   : _dieU;
    final fireOn    = left ? _fireOnS : _fireOnU;
    final iceOn     = left ? _iceOnS  : _iceOnU;
    final shieldOn  = left ? _shieldS : _shieldU;
    final dieCtrl   = left ? _dieCtrlS : _dieCtrlU;
    final shakeCtrl = left ? _shakeCtrlS : _shakeCtrlU;

    Widget img = left
        ? Image.asset('assets/images/robot_white.png', height: 235, fit: BoxFit.contain)
        : Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..scale(-1.0, 1.0),
      child: Image.asset('assets/images/robot_pink.png', height: 235, fit: BoxFit.contain),
    );

    Widget body = Stack(children: [
      img,
      if (fireOn)
        AnimatedBuilder(
          animation: _fireCtrl,
          builder: (_, __) => SizedBox(
            width: 130, height: 235,
            child: CustomPaint(
              painter: FireEffectPainter(0.8, Colors.orangeAccent, _fireCtrl.value),
            ),
          ),
        ),
      if (iceOn)
        Container(
          width: 130, height: 235,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.cyanAccent.withValues(alpha: 0.5),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
      if (shieldOn)
        Container(
          width: 130, height: 235,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Colors.cyanAccent.withValues(alpha: 0.8),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.cyanAccent.withValues(alpha: 0.4),
                blurRadius: 18,
                spreadRadius: 4,
              ),
            ],
          ),
        ),
    ]);

    if (isDying) {
      body = AnimatedBuilder(
        animation: dieCtrl,
        builder: (_, child) {
          final t = dieCtrl.value;
          return Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.identity()
              ..scale(1.0 - t * 0.85, 1.0 - t * 0.85)
              ..rotateZ((left ? -1 : 1) * t * 0.6)
              ..translate(0.0, t * 120),
            child: Opacity(opacity: (1 - t).clamp(0.0, 1.0), child: child),
          );
        },
        child: body,
      );
    }

    return Positioned(
      left:  left ? 0 : null,
      right: left ? null : 0,
      top: 8,
      width: sw * 0.47,
      child: Column(children: [
        AnimatedOpacity(
          opacity: (left ? _showSpeechS : _showSpeechU) ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: _buildSpeechBubble(left ? _speechS : _speechU, left),
        ),
        const SizedBox(height: 2),
        AnimatedBuilder(
          animation: Listenable.merge([_floatCtrl, shakeCtrl]),
          builder: (_, child) {
            final fy = left ? _floatCtrl.value * 9.0 : (1 - _floatCtrl.value) * 9.0;
            final sx = shakeCtrl.isAnimating
                ? (left ? 1.0 : -1.0) * 10 * sin(shakeCtrl.value * pi * 5) * (1 - shakeCtrl.value)
                : 0.0;
            return Transform.translate(offset: Offset(sx, -fy), child: child);
          },
          child: body,
        ),
      ]),
    );
  }

  Widget _buildSpeechBubble(String text, bool left) {
    final c = left ? const Color(0xFF00D4FF) : const Color(0xFFFF77CC);
    return Container(
      margin: EdgeInsets.only(left: left ? 8 : 0, right: left ? 0 : 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.withValues(alpha: 0.6)),
        boxShadow: [BoxShadow(color: c.withValues(alpha: 0.3), blurRadius: 10)],
      ),
      child: Text(
        text,
        style: TextStyle(color: c, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildEventBanner() {
    return Positioned(
      top: 35, left: 0, right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.8)),
            boxShadow: [BoxShadow(color: Colors.amber.withValues(alpha: 0.4), blurRadius: 20)],
          ),
          child: Text(
            _eventText,
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildComboBadge() {
    return Positioned(
      top: 80, left: 0, right: 0,
      child: Center(
        child: Column(children: [
          Text(
            '$_comboCount×',
            style: TextStyle(
              color: Colors.amber,
              fontSize: _comboCount >= 5 ? 48 : 38,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(color: Colors.amber.withValues(alpha: 0.8), blurRadius: 20)],
            ),
          ),
          const Text(
            'COMBO',
            style: TextStyle(
              color: Colors.amber, fontSize: 10, letterSpacing: 5, fontWeight: FontWeight.bold,
            ),
          ),
        ]),
      ),
    );
  }

  // ── MAIN UI ───────────────────────────────────────────────
  Widget _buildUI() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Names + score
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildFighterName('Суперскрим', const Color(0xFF00D4FF), _lvlS),
              _buildScoreBadge(),
              _buildFighterName('Ультратрон', const Color(0xFFFF77CC), _lvlU),
            ],
          ),
          const SizedBox(height: 5),

          // HP bars
          Row(children: [
            Expanded(child: HpBar(
              current: superscream.energy, max: _maxS, color: const Color(0xFF00AAFF),
            )),
            const SizedBox(width: 10),
            Expanded(child: HpBar(
              current: ultratron.energy, max: _maxU,
              color: const Color(0xFFFF55BB), reversed: true,
            )),
          ]),
          const SizedBox(height: 4),

          // HP numbers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  '⚡ ${superscream.energy}',
                  style: const TextStyle(
                    color: Color(0xFF00AAFF), fontSize: 12, fontWeight: FontWeight.bold,
                  ),
                ),
                _buildRageIndicator(true),
              ]),
              if (_shieldS || _shieldU) _buildShieldIndicator(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(
                  '${ultratron.energy} ⚡',
                  style: const TextStyle(
                    color: Color(0xFFFF55BB), fontSize: 12, fontWeight: FontWeight.bold,
                  ),
                ),
                _buildRageIndicator(false),
              ]),
            ],
          ),
          const SizedBox(height: 8),

          // Winner + stats
          if (_winnerText.isNotEmpty) ...[
            Center(
              child: Text(
                _winnerText,
                style: const TextStyle(
                  color: Color(0xFFFFEE88), fontSize: 21, fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.orange, blurRadius: 16)],
                ),
              ),
            ),
            const SizedBox(height: 6),
            _buildMatchStats(),
            const SizedBox(height: 8),
          ],

          // START
          if (!_started) _buildStartBtn(),

          // BATTLE controls
          if (_started && !_over) ...[
            _buildComboDots(),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: _buildAtkCard(kAtkS[_idxS], isSuper: true)),
              const SizedBox(width: 8),
              Expanded(child: _uVisible
                  ? _buildAtkCard(kAtkU[_idxU], isSuper: false)
                  : const SizedBox()),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: _buildSwitchBtn(true)),
              const SizedBox(width: 8),
              Expanded(child: _buildSwitchBtn(false)),
            ]),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: _buildHideBtn(),
            ),
          ],

          // RESTART
          if (_over) _buildRestartBtn(),
        ],
      ),
    );
  }

  Widget _buildFighterName(String name, Color c, int lvl) {
    return Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
      Text(
        name,
        style: TextStyle(
          color: c, fontSize: 13, fontWeight: FontWeight.bold,
          shadows: [Shadow(color: c.withValues(alpha: 0.8), blurRadius: 10)],
        ),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: c.withValues(alpha: 0.3)),
        ),
        child: Text(
          'LVL $lvl',
          style: TextStyle(color: c.withValues(alpha: 0.8), fontSize: 8, letterSpacing: 1),
        ),
      ),
    ]);
  }

  Widget _buildScoreBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        '$_winsS  🏆  $_winsU',
        style: const TextStyle(
          color: Color(0xFFFFD700), fontSize: 14, fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildRageIndicator(bool isS) {
    final rage = _rageMultiplier(isS);
    if (rage < 1.3) return const SizedBox(height: 12);
    final label = rage > 1.7 ? '😡 ЯРОСТЬ ×${rage.toStringAsFixed(1)}' : '⚡ ×${rage.toStringAsFixed(1)}';
    return Text(
      label,
      style: TextStyle(
        color: Colors.redAccent.shade100, fontSize: 9, fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildShieldIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.cyanAccent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.5)),
      ),
      child: Text(
        '${_shieldS ? "🛡️ S" : ""}${_shieldS && _shieldU ? " " : ""}${_shieldU ? "🛡️ U" : ""}',
        style: const TextStyle(color: Colors.cyanAccent, fontSize: 11),
      ),
    );
  }

  Widget _buildMatchStats() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _statItem('⚔️ $_totalAtk', 'атак'),
        _statItem('🌪️ $_maxCombo×', 'макс комбо'),
        _statItem('💥 $_totalDmg', 'урона'),
      ],
    );
  }

  Widget _statItem(String val, String lbl) {
    return Column(children: [
      Text(val, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
      Text(lbl, style: const TextStyle(color: Colors.white30, fontSize: 9, letterSpacing: 1)),
    ]);
  }

  Widget _buildComboDots() {
    return Row(children: [
      ...List.generate(3, (i) => Padding(
        padding: const EdgeInsets.only(right: 5),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 10, height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _comboCount > i ? Colors.amber : Colors.white.withValues(alpha: 0.1),
            boxShadow: _comboCount > i
                ? [BoxShadow(color: Colors.amber.withValues(alpha: 0.7), blurRadius: 8)]
                : null,
          ),
        ),
      )),
      Text(
        'COMBO',
        style: TextStyle(
          color: _comboCount >= 1 ? Colors.amber.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.2),
          fontSize: 9, letterSpacing: 3, fontWeight: FontWeight.bold,
        ),
      ),
      if (_doubleNext) ...[
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.6)),
          ),
          child: const Text(
            '⚡ ×2 СЛЕДУЮЩИЙ',
            style: TextStyle(color: Colors.amber, fontSize: 8, letterSpacing: 0.5),
          ),
        ),
      ],
    ]);
  }

  Widget _buildAtkCard(AtkData d, {required bool isSuper}) {
    final base   = isSuper ? const Color(0xFF001055) : const Color(0xFF550011);
    final accent = isSuper ? const Color(0xFF00AAFF) : const Color(0xFFFF55BB);
    return GestureDetector(
      onTap: _busy ? null : () => _fire(d, isSuper),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        height: 82,
        decoration: BoxDecoration(
          color: _busy ? base.withValues(alpha: 0.3) : base.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: _busy ? 0.1 : 0.25)),
          boxShadow: _busy ? null : [BoxShadow(color: accent.withValues(alpha: 0.12), blurRadius: 12)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${d.icon}  ${d.name}',
              style: TextStyle(
                color: _busy ? Colors.white24 : Colors.white,
                fontSize: 12, fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              isSuper ? 'Суперскрим' : 'Ультратрон',
              style: TextStyle(
                color: Colors.white.withValues(alpha: _busy ? 0.2 : 0.45),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchBtn(bool isS) {
    final d   = isS ? kAtkS[_idxS] : kAtkU[_idxU];
    final idx = isS ? _idxS : _idxU;
    return GestureDetector(
      onTap: _busy ? null : () {
        setState(() {
          if (isS) {
            _idxS = (_idxS + 1) % kAtkS.length;
          } else {
            _idxU = (_idxU + 1) % kAtkU.length;
          }
          _comboCount = 0;
        });
      },
      child: Container(
        height: 34,
        decoration: BoxDecoration(
          color: (isS ? const Color(0xFF001055) : const Color(0xFF550011)).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Center(
          child: Text(
            '🔄 ${d.icon}  ${idx + 1}/4',
            style: TextStyle(
              color: Colors.white.withValues(alpha: _busy ? 0.2 : 0.7),
              fontSize: 11, fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHideBtn() {
    return TextButton.icon(
      style: TextButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.06),
        foregroundColor: Colors.white60,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: Colors.white12),
        ),
      ),
      icon: const Text('👻', style: TextStyle(fontSize: 13)),
      label: const Text('Скрыть', style: TextStyle(fontSize: 12)),
      onPressed: _hideU,
    );
  }

  Widget _buildStartBtn() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0044CC),
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 58),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
      onPressed: () {
        setState(() {
          _started  = true;
          _uVisible = true;
        });
        _playIntroVoices();
        _scheduleEvent();
      },
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.play_arrow_rounded, size: 26),
          SizedBox(width: 8),
          Text('START', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
        ],
      ),
    );
  }

  Widget _buildRestartBtn() {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFFFCC00),
        foregroundColor: Colors.black,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
      icon: const Icon(Icons.refresh_rounded, size: 22),
      label: const Text(
        'Начать снова',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      onPressed: _restart,
    );
  }

  // ── Painter selector ──────────────────────────────────────
  CustomPainter _getPainter(double v) {
    switch (_atk) {
      case AtkType.blackHole: return BlackHolePainter(v, _goRight);
      case AtkType.lightning: return LightningPainter(v, _goRight);
      case AtkType.ice:       return IcePainter(v, _goRight);
      case AtkType.gravity:   return GravityPainter(v, _goRight);
      case AtkType.meteor:    return MeteorPainter(v, _goRight);
      case AtkType.shockwave: return ShockwavePainter(v, _goRight);
      case AtkType.plasma:    return PlasmaPainter(v, _goRight);
      case AtkType.comet:     return CometPainter(v, _goRight);
      default:                return BlackHolePainter(v, _goRight);
    }
  }
}