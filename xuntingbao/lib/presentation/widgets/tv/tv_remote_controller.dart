import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_theme.dart';

class TvRemoteController extends StatelessWidget {
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onSeekForward;
  final VoidCallback onSeekBackward;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onHome;

  const TvRemoteController({
    super.key,
    required this.onPlay,
    required this.onPause,
    required this.onSeekForward,
    required this.onSeekBackward,
    required this.onPrevious,
    required this.onNext,
    required this.onBack,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.95),
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildControlRow([
            _buildButton(
              icon: Icons.home,
              label: '首页',
              onPressed: onHome,
              isHighlight: false,
            ),
            _buildButton(
              icon: Icons.arrow_back,
              label: '返回',
              onPressed: onBack,
              isHighlight: false,
            ),
          ]),
          const SizedBox(height: AppSizes.paddingM),
          _buildControlRow([
            _buildButton(
              icon: Icons.skip_previous,
              label: '上一个',
              onPressed: onPrevious,
            ),
            _buildButton(
              icon: Icons.replay_10,
              label: '-10秒',
              onPressed: onSeekBackward,
            ),
            _buildButton(
              icon: Icons.play_arrow,
              label: '播放',
              onPressed: onPlay,
              isHighlight: true,
            ),
            _buildButton(
              icon: Icons.forward_10,
              label: '+10秒',
              onPressed: onSeekForward,
            ),
            _buildButton(
              icon: Icons.skip_next,
              label: '下一个',
              onPressed: onNext,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildControlRow(List<Widget> children) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: children.map((child) {
        final index = children.indexOf(child);
        return Padding(
          padding: EdgeInsets.only(
            left: index > 0 ? AppSizes.paddingS : 0,
          ),
          child: child,
        );
      }).toList(),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isHighlight = false,
  }) {
    return Material(
      color: isHighlight ? AppColors.primary : AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(AppSizes.radiusM),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        child: Container(
          width: 80,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingM,
            vertical: AppSizes.paddingS,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 32,
                color: isHighlight ? Colors.white : AppColors.textPrimary,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: isHighlight ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TvFocusableGrid extends StatelessWidget {
  final int crossAxisCount;
  final List<Widget> children;
  final double spacing;
  final EdgeInsets padding;

  const TvFocusableGrid({
    super.key,
    this.crossAxisCount = 4,
    required this.children,
    this.spacing = 16,
    this.padding = const EdgeInsets.all(24),
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: spacing,
        crossAxisSpacing: spacing,
        childAspectRatio: 280 / 200,
      ),
      itemCount: children.length,
      itemBuilder: (context, index) {
        return children[index];
      },
    );
  }
}
