import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/test_drive_event.dart';
import 'poster_card.dart';

/// Posters that slide by themselves every 3 seconds and loop.
/// Sliding stops while the driver is touching them.
class PosterCarousel extends StatefulWidget {
  const PosterCarousel({super.key, required this.events, required this.onTap});

  final List<TestDriveEvent> events;
  final ValueChanged<TestDriveEvent> onTap;

  @override
  State<PosterCarousel> createState() => _PosterCarouselState();
}

class _PosterCarouselState extends State<PosterCarousel> {
  static const _gap = 12.0;

  /// Space under the poster for the place and dates card.
  static const _infoHeight = 77.0;

  PageController? _controller;
  Timer? _timer;
  double _width = 0;
  late double _posterSize;
  late int _page;

  int get _count => widget.events.length;
  bool get _loops => _count > 1;

  @override
  void initState() {
    super.initState();
    // Start far from 0 so the driver can also swipe backwards.
    _page = _loops ? _count * 1000 : 0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateSize();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  /// Fits the posters to the screen width, and again if the phone is rotated.
  void _updateSize() {
    final width = MediaQuery.sizeOf(context).width - AppTheme.pageMargin * 2;
    if (width == _width) return;

    _width = width;
    // 240 px on Figma's 343 px wide body. Capped for tablets.
    _posterSize = (width * 240 / 343).clamp(0.0, 400.0);

    final oldController = _controller;
    _controller = PageController(
      initialPage: _page,
      viewportFraction: (_posterSize + _gap) / width,
    );
    if (oldController != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => oldController.dispose(),
      );
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (!_loops || MediaQuery.disableAnimationsOf(context)) return;
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _slideToNext());
  }

  void _slideToNext() {
    final isOnScreen = ModalRoute.of(context)?.isCurrent ?? true;
    final controller = _controller;
    if (!isOnScreen || controller == null || !controller.hasClients) return;

    controller.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Listener(
          onPointerDown: (_) => _timer?.cancel(),
          onPointerUp: (_) => _startTimer(),
          onPointerCancel: (_) => _startTimer(),
          child: SizedBox(
            height: _posterSize + _infoHeight,
            child: PageView.builder(
              // A new controller needs a new PageView to use its start page.
              key: ValueKey(_controller),
              controller: _controller,
              padEnds: false,
              itemCount: _loops ? null : _count,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, page) {
                final event = widget.events[page % _count];
                return Align(
                  alignment: Alignment.topLeft,
                  child: PosterCard(
                    event: event,
                    size: _posterSize,
                    onTap: () => widget.onTap(event),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (_loops)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              for (var i = 0; i < _count; i++)
                _Dot(active: i == _page % _count),
            ],
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: active ? 18 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: active ? AppColors.greenActive : AppColors.dotInactive,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
