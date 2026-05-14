import 'package:flutter/material.dart';
import '../../../domain/entities/media_item.dart';
import '../../core/constants/app_theme.dart';

class PhoneAudioCard extends StatelessWidget {
  final MediaItem audio;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final bool isPlaying;
  final bool isCompleted;

  const PhoneAudioCard({
    super.key,
    required this.audio,
    required this.onTap,
    this.onDelete,
    this.isPlaying = false,
    this.isCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isPlaying ? AppColors.primary.withOpacity(0.1) : AppColors.surface,
      elevation: isPlaying ? 4 : 1,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingM,
        vertical: AppSizes.paddingS,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        side: BorderSide(
          color: isPlaying ? AppColors.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppColors.success.withOpacity(0.2)
                      : AppColors.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                ),
                child: Icon(
                  isCompleted
                      ? Icons.check_circle
                      : (isPlaying ? Icons.volume_up : Icons.headphones),
                  size: 28,
                  color: isCompleted ? AppColors.success : AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      audio.name,
                      style: AppTextStyles.subtitle.copyWith(
                        color: isCompleted
                            ? AppColors.textHint
                            : AppColors.textPrimary,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          audio.formattedDuration,
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(width: AppSizes.paddingM),
                        Text(
                          audio.formattedSize,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isPlaying)
                Container(
                  padding: const EdgeInsets.all(AppSizes.paddingS),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppSizes.radiusXL),
                  ),
                  child: const Icon(
                    Icons.pause,
                    color: Colors.white,
                    size: 24,
                  ),
                )
              else
                Icon(
                  Icons.play_circle_outline,
                  size: 40,
                  color: AppColors.textHint,
                ),
              if (onDelete != null) ...[
                const SizedBox(width: AppSizes.paddingS),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: AppColors.textHint,
                  onPressed: onDelete,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
