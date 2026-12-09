import 'package:flutter/material.dart';

import '../../core/theme/atmos_theme.dart';

class ShimmerLoadingView extends StatefulWidget {
  const ShimmerLoadingView({super.key});

  @override
  State<ShimmerLoadingView> createState() => _ShimmerLoadingViewState();
}

class _ShimmerLoadingViewState extends State<ShimmerLoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final fill = Color.lerp(
          colors.shimmerBase,
          colors.shimmerHighlight,
          _controller.value,
        )!;

        return Column(
          children: [
            _SkeletonBox(height: 230, color: fill, radius: 28),
            const SizedBox(height: 16),
            _SkeletonBox(height: 148, color: fill, radius: 24),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.52,
              children: List.generate(
                4,
                (_) => _SkeletonBox(height: 100, color: fill, radius: 22),
              ),
            ),
            const SizedBox(height: 16),
            _SkeletonBox(height: 240, color: fill, radius: 24),
          ],
        );
      },
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.height,
    required this.color,
    required this.radius,
  });

  final double height;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
