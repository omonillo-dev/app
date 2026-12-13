import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../api/api_client.dart';
import '../../models/models.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_icons.dart';
import '../../widgets/common.dart';
import '../../widgets/fx.dart';

/// Plays one lesson of a course, keeps the student's notes for it, and lists
/// the course's lessons underneath.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.course, required this.initialIndex});

  final Course course;
  final int initialIndex;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late int _index = widget.initialIndex;
  late final Set<int> _done = {
    for (final lesson in widget.course.lessons)
      if (lesson.isCompleted) lesson.id,
  };
  bool _saving = false;
  final _scroll = ScrollController();

  List<Lesson> get _lessons => widget.course.lessons;

  Lesson get _lesson => _lessons[_index];

  int? _neighbour(int step) {
    for (var i = _index + step; i >= 0 && i < _lessons.length; i += step) {
      if (!_lessons[i].isLocked) return i;
    }
    return null;
  }

  void _go(int index) {
    if (index == _index || _lessons[index].isLocked) return;
    setState(() => _index = index);
    _scroll.animateTo(0, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _toggleDone() async {
    final session = SessionScope.of(context, listen: false);
    final lesson = _lesson;
    final finished = _done.contains(lesson.id);
    setState(() => _saving = true);
    try {
      if (finished) {
        await session.api.delete('/lessons/${lesson.id}/complete');
        _done.remove(lesson.id);
      } else {
        await session.api.post('/lessons/${lesson.id}/complete');
        _done.add(lesson.id);
      }
      session.touchData();
      if (!mounted) return;
      if (!finished) {
        final next = _neighbour(1);
        showCelebration(
          context,
          title: 'Barakalla!',
          subtitle: next == null ? 'Kursdagi ochiq darslar tugadi.' : 'Dars tugatildi. Keyingisiga o‘ting.',
        );
      }
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _lesson;
    final finished = _done.contains(lesson.id);
    final previous = _neighbour(-1);
    final next = _neighbour(1);

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: CircleIconButton(
              icon: AppIcons.arrowLeftBold,
              size: 40,
              tooltip: 'Orqaga',
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        title: Text(widget.course.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(20, 6, 20, MediaQuery.paddingOf(context).bottom + 28),
        children: [
          // Player
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              boxShadow: AppShadows.glow(AppColors.violet, alpha: 0.18),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: _Player(key: ValueKey(lesson.id), playback: lesson.playback),
              ),
            ),
          ),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(anim), child: child),
            ),
            child: Column(
              key: ValueKey(lesson.id),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        lesson.title,
                        style: const TextStyle(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w700, height: 1.25, letterSpacing: -0.4),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
                      ),
                      child: Text(
                        '${_index + 1}-dars • ${_lessons.length} ta',
                        style: const TextStyle(color: AppColors.text, fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (lesson.durationMinutes != null) Pill(label: '${lesson.durationMinutes} daqiqa', icon: AppIcons.clock),
                    if (lesson.isPreview) Pill(label: 'Bepul dars', icon: AppIcons.giftFill, background: AppColors.violetInk, foreground: AppColors.lilac),
                    if (finished)
                      Pill(label: 'Tugatilgan', icon: AppIcons.checkCircleFill, background: AppColors.successSoft, foreground: AppColors.success)
                          .animate()
                          .scaleXY(begin: 0.6, end: 1, curve: Curves.easeOutBack, duration: 450.ms),
                  ],
                ),
                if (lesson.description != null && lesson.description!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(lesson.description!, style: const TextStyle(color: AppColors.textMuted, fontSize: 14.5, height: 1.6)),
                ],
                const SizedBox(height: 20),
                _NotesCard(key: ValueKey('notes-${lesson.id}'), lessonId: lesson.id),
                const SizedBox(height: 20),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: finished
                      ? SizedBox(
                          key: const ValueKey('undo'),
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _saving ? null : _toggleDone,
                            icon: Glyph(AppIcons.arrowCounterClockwiseBold, size: 18),
                            label: const Text('Tugatilmagan deb belgilash'),
                          ),
                        )
                      : GradientButton(
                          key: const ValueKey('done'),
                          label: 'Darsni tugatdim',
                          icon: AppIcons.checkCircleBold,
                          busy: _saving,
                          onPressed: _toggleDone,
                        ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: previous == null ? null : () => _go(previous),
                        icon: Glyph(AppIcons.caretLeftBold, size: 18),
                        label: const Text('Oldingi'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        iconAlignment: IconAlignment.end,
                        onPressed: next == null ? null : () => _go(next),
                        icon: Glyph(AppIcons.caretRightBold, size: 18),
                        label: const Text('Keyingi'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          const Text('Kurs darslari', style: TextStyle(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: -0.3)),
          const SizedBox(height: 14),
          for (var i = 0; i < _lessons.length; i++) ...[
            _ModuleRow(
              number: i + 1,
              lesson: _lessons[i],
              current: i == _index,
              done: _done.contains(_lessons[i].id),
              onTap: () => _go(i),
            ).entrance(i.clamp(0, 10), stepMs: 40),
            const SizedBox(height: 10),
          ],
          if (!widget.course.isEnrolled && _lessons.any((l) => l.isLocked)) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Glyph(AppIcons.lockSimpleFill, size: 14, color: AppColors.textMuted),
                const SizedBox(width: 6),
                const Flexible(
                  child: Text('Qolgan darslar kursni olgandan keyin ochiladi.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Lesson row of the course list: number, title, length and a state mark.
class _ModuleRow extends StatelessWidget {
  const _ModuleRow({required this.number, required this.lesson, required this.current, required this.done, required this.onTap});

  final int number;
  final Lesson lesson;
  final bool current;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locked = lesson.isLocked;
    final Widget mark;
    if (locked) {
      mark = _Mark(color: AppColors.surfaceTop, child: Glyph(AppIcons.lockSimpleFill, size: 14, color: AppColors.textFaint));
    } else if (done) {
      mark = _Mark(color: AppColors.violet, glow: true, child: Glyph(AppIcons.checkBold, size: 15, color: Colors.white, weight: FontWeight.w700));
    } else if (current) {
      mark = _Mark(color: AppColors.violetInk, child: Glyph(AppIcons.playFill, size: 13, color: AppColors.violetBright))
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(begin: 1, end: 1.1, duration: 800.ms, curve: Curves.easeInOut);
    } else {
      mark = _Mark(color: AppColors.surfaceTop, child: Glyph(AppIcons.checkBold, size: 15, color: AppColors.textFaint));
    }

    return Semantics(
      button: !locked,
      selected: current,
      child: Pressable(
        onTap: locked ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
          decoration: BoxDecoration(
            gradient: current ? AppGradients.card : null,
            color: current ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: current ? AppColors.violet.withValues(alpha: 0.55) : Colors.white.withValues(alpha: 0.06),
              width: current ? 1.2 : 1,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 22,
                child: Text('$number',
                    style: TextStyle(color: current ? AppColors.violetBright : AppColors.text, fontSize: 15, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: locked ? AppColors.textMuted : AppColors.text,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (lesson.durationMinutes != null || lesson.isPreview) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (lesson.durationMinutes != null) ...[
                            Glyph(AppIcons.clock, size: 13, color: AppColors.textMuted),
                            const SizedBox(width: 4),
                            Text('${lesson.durationMinutes} daq', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                          ],
                          if (lesson.isPreview && locked == false && lesson.durationMinutes != null) const SizedBox(width: 10),
                          if (lesson.isPreview)
                            const Text('Bepul', style: TextStyle(color: AppColors.violetBright, fontSize: 12, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              mark,
            ],
          ),
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.color, required this.child, this.glow = false});

  final Color color;
  final Widget child;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: glow ? AppShadows.glow(AppColors.violet, alpha: 0.45) : null,
      ),
      child: Center(child: child),
    );
  }
}

/// Private notes for a lesson, saved on this device while typing.
class _NotesCard extends StatefulWidget {
  const _NotesCard({super.key, required this.lessonId});

  final int lessonId;

  @override
  State<_NotesCard> createState() => _NotesCardState();
}

class _NotesCardState extends State<_NotesCard> {
  final _text = TextEditingController();
  Timer? _debounce;
  bool _saved = false;

  String get _key => 'cholpon.note.${widget.lessonId}';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final value = prefs.getString(_key);
      if (mounted && value != null) _text.text = value;
    });
  }

  void _changed(String value) {
    _debounce?.cancel();
    if (_saved) setState(() => _saved = false);
    _debounce = Timer(const Duration(milliseconds: 700), () => _save(value));
  }

  Future<void> _save(String value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value.trim().isEmpty) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, value);
    }
    if (mounted) setState(() => _saved = value.trim().isNotEmpty);
  }

  @override
  void dispose() {
    // Keep the last keystrokes when the screen closes mid-debounce.
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      _save(_text.text);
    }
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: AppColors.violetInk, borderRadius: BorderRadius.circular(10)),
                child: Center(child: Glyph(AppIcons.notePencil, size: 17, color: AppColors.violetBright)),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Eslatmalarim', style: TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _saved
                    ? Container(
                        key: const ValueKey('saved'),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppColors.violet,
                          borderRadius: BorderRadius.circular(99),
                          boxShadow: AppShadows.glow(AppColors.violet, alpha: 0.4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Glyph(AppIcons.checkBold, size: 13, color: Colors.white, weight: FontWeight.w700),
                            const SizedBox(width: 5),
                            const Text('Saqlandi', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )
                    : const SizedBox(key: ValueKey('idle'), height: 30),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            onChanged: _changed,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(color: AppColors.text, fontSize: 14, height: 1.5),
            decoration: InputDecoration(
              hintText: 'Dars davomida eslatma yozing… (avtomatik saqlanadi)',
              hintMaxLines: 2,
              fillColor: AppColors.surfaceHigh,
              contentPadding: const EdgeInsets.all(14),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.violet, width: 1.3)),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Eslatmalar faqat shu qurilmada saqlanadi.', style: TextStyle(color: AppColors.textFaint, fontSize: 11.5)),
        ],
      ),
    );
  }
}

class _Player extends StatefulWidget {
  const _Player({super.key, required this.playback});

  final Playback? playback;

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  VideoPlayerController? _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    final playback = widget.playback;
    if (playback != null && playback.isNative) {
      final controller = VideoPlayerController.networkUrl(Uri.parse(playback.src));
      _controller = controller;
      controller.initialize().then((_) {
        if (mounted) setState(() {});
      }).catchError((Object error) {
        if (mounted) setState(() => _error = 'Videoni yuklab bo‘lmadi.');
      });
      controller.addListener(_onTick);
    }
  }

  void _onTick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _openExternal() async {
    final src = widget.playback?.src;
    if (src == null) return;
    final ok = await launchUrl(Uri.parse(src), mode: LaunchMode.inAppBrowserView);
    if (!ok && mounted) showMessage(context, 'Videoni ochib bo‘lmadi.');
  }

  void _seek(int seconds) {
    final c = _controller!;
    final target = c.value.position + Duration(seconds: seconds);
    c.seekTo(target < Duration.zero ? Duration.zero : (target > c.value.duration ? c.value.duration : target));
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: ColoredBox(color: Colors.black, child: _content()),
    );
  }

  Widget _content() {
    final playback = widget.playback;
    final controller = _controller;

    if (playback == null) {
      return _PlayerMessage(icon: AppIcons.lockKeyDuotone, text: 'Bu dars kursni olgandan keyin ochiladi.');
    }

    if (controller == null || _error != null) {
      return DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(colors: [Color(0xFF2A2050), AppColors.bg], radius: 1.1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(_error!, style: const TextStyle(color: Colors.white70)),
              ),
            Pressable(
              onTap: _openExternal,
              child: _RoundControl(size: 64, filled: true, child: Glyph(AppIcons.playFill, color: Colors.white, size: 26))
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scaleXY(begin: 1, end: 1.08, duration: 900.ms, curve: Curves.easeInOut),
            ),
            const SizedBox(height: 12),
            const Text('Videoni ochish', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(
              playback.type == 'iframe' ? 'Video pleyerda ochiladi' : 'Video havola orqali ochiladi',
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
      );
    }

    if (!controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4));
    }

    final value = controller.value;
    final total = value.duration.inMilliseconds;
    final played = total == 0 ? 0.0 : value.position.inMilliseconds / total;

    return Stack(
      fit: StackFit.expand,
      children: [
        Center(child: AspectRatio(aspectRatio: value.aspectRatio, child: VideoPlayer(controller))),
        // Bottom scrim keeps the controls readable on bright footage.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, Color(0xB3000000)],
              begin: Alignment.center,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SeekButton(back: true, onTap: () => _seek(-10)),
              const SizedBox(width: 22),
              Pressable(
                onTap: () => value.isPlaying ? controller.pause() : controller.play(),
                child: _RoundControl(
                  size: 54,
                  child: Glyph(value.isPlaying ? AppIcons.pauseFill : AppIcons.playFill, color: Colors.white, size: 22),
                ),
              ),
              const SizedBox(width: 22),
              _SeekButton(back: false, onTap: () => _seek(10)),
            ],
          ),
        ),
        Positioned(
          left: 14,
          right: 14,
          bottom: 10,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Pressable(
                    onTap: () => controller.setVolume(value.volume > 0 ? 0 : 1),
                    child: Glyph(AppIcons.speakerHighFill,
                        size: 18, color: value.volume > 0 ? Colors.white : Colors.white38),
                  ),
                  const Spacer(),
                  Text('${_time(value.position)} / ${_time(value.duration)}',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                ],
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => controller.seekTo(value.duration * (d.localPosition.dx / constraints.maxWidth).clamp(0.0, 1.0)),
                  onHorizontalDragUpdate: (d) =>
                      controller.seekTo(value.duration * (d.localPosition.dx / constraints.maxWidth).clamp(0.0, 1.0)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Stack(
                      children: [
                        Container(height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
                        FractionallySizedBox(
                          widthFactor: played.clamp(0.0, 1.0),
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [AppColors.violetBright, AppColors.violet]),
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: AppShadows.glow(AppColors.violet, alpha: 0.6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _time(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return d.inHours > 0 ? '${d.inHours}:$minutes:$seconds' : '$minutes:$seconds';
  }
}

/// Frosted round control on the video.
class _RoundControl extends StatelessWidget {
  const _RoundControl({required this.size, required this.child, this.filled = false});

  final double size;
  final Widget child;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.violet : Colors.white.withValues(alpha: 0.16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        boxShadow: filled ? AppShadows.glow(AppColors.violet, alpha: 0.5) : null,
      ),
      child: Center(child: child),
    );
  }
}

class _SeekButton extends StatelessWidget {
  const _SeekButton({required this.back, required this.onTap});

  final bool back;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: back ? '10 soniya orqaga' : '10 soniya oldinga',
      child: Pressable(
        onTap: onTap,
        child: _RoundControl(
          size: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Glyph(back ? AppIcons.arrowCounterClockwiseBold : AppIcons.arrowClockwiseBold, size: 26, color: Colors.white),
              const Text('10', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerMessage extends StatelessWidget {
  const _PlayerMessage({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Glyph(icon, color: AppColors.violetBright, size: 38),
          const SizedBox(height: 10),
          Text(text, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
