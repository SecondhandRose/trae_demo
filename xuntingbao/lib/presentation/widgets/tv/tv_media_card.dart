import 'package:flutter/material.dart';
import '../../../domain/entities/media_item.dart';
import '../../core/constants/app_theme.dart';

class TvMediaCard extends StatefulWidget {
  final MediaItem media;
  final VoidCallback onTap;
  final bool isSelected;
  final double width;
  final double height;

  const TvMediaCard({
    super.key,
    required this.media,
    required this.onTap,
    this.isSelected = false,
    this.width = 280,
    this.height = 200,
  });

  @override
  State<TvMediaCard> createState() => _TvMediaCardState();
}

class _TvMediaCardState extends State<TvMediaCard> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (focused) {
        setState(() {
          _isFocused = focused;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: _isFocused ? AppColors.primaryLight : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusL),
            border: Border.all(
              color: _isFocused ? AppColors.primary : Colors.transparent,
              width: 3,
            ),
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                    )
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusL - 2),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.media.isFolder)
                  _buildFolderContent()
                else
                  _buildMediaContent(),

                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(AppSizes.paddingM),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.8),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.media.name,
                          style: AppTextStyles.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSizes.paddingXS),
                        Row(
                          children: [
                            _buildTag(),
                            const Spacer(),
                            if (widget.media.duration != null)
                              Text(
                                widget.media.formattedDuration,
                                style: AppTextStyles.caption,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFolderContent() {
    return Container(
      color: AppColors.surfaceLight,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.folder,
              size: 64,
              color: _isFocused ? AppColors.primary : AppColors.textHint,
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              '点击进入',
              style: AppTextStyles.caption.copyWith(
                color: _isFocused ? AppColors.primary : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaContent() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: AppColors.surfaceLight,
          child: widget.media.thumbnailUrl != null
              ? Image.network(
                  widget.media.thumbnailUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildPlaceholder(),
                )
              : _buildPlaceholder(),
        ),
        if (widget.media.isVideo)
          Positioned(
            top: AppSizes.paddingM,
            right: AppSizes.paddingM,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingS,
                vertical: AppSizes.paddingXS,
              ),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.play_arrow,
                    size: 16,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '视频',
                    style: AppTextStyles.caption.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        if (widget.media.isAudio)
          Positioned(
            top: AppSizes.paddingM,
            right: AppSizes.paddingM,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingS,
                vertical: AppSizes.paddingXS,
              ),
              decoration: BoxDecoration(
                color: AppColors.secondary.withOpacity(0.9),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.headphones,
                    size: 16,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '音频',
                    style: AppTextStyles.caption.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Icon(
        widget.media.isVideo ? Icons.video_library : Icons.audiotrack,
        size: 48,
        color: AppColors.textHint,
      ),
    );
  }

  Widget _buildTag() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingS,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.8),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Text(
        widget.media.formattedSize,
        style: AppTextStyles.caption.copyWith(color: Colors.white),
      ),
    );
  }
}
