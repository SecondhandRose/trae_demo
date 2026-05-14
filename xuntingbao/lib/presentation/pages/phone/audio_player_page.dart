import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_theme.dart';
import '../../../domain/entities/media_item.dart';
import '../../../services/player/audio_player_service.dart';
import '../../blocs/listen/listen_bloc.dart';
import '../../widgets/common/common.dart';

class AudioPlayerPage extends StatefulWidget {
  const AudioPlayerPage({super.key});

  @override
  State<AudioPlayerPage> createState() => _AudioPlayerPageState();
}

class _AudioPlayerPageState extends State<AudioPlayerPage> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ListenBloc, ListenState>(
      builder: (context, state) {
        if (state is ListenPlaying || state is ListenPaused) {
          final currentAudio = state is ListenPlaying
              ? state.currentAudio
              : (state as ListenPaused).currentAudio;
          final isPlaying = state is ListenPlaying;
          final position = state is ListenPlaying
              ? state.position
              : (state as ListenPaused).position;
          final duration = state is ListenPlaying
              ? state.duration
              : (state as ListenPaused).duration;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.keyboard_arrow_down, size: 32),
                onPressed: () => Navigator.of(context).pop(),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.playlist_play),
                  onPressed: () => _showPlaylistSheet(context, state),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: Column(
                children: [
                  const Spacer(),
                  _buildAlbumArt(currentAudio),
                  const SizedBox(height: AppSizes.paddingXL),
                  _buildTrackInfo(currentAudio),
                  const Spacer(),
                  _buildProgressBar(position, duration),
                  const SizedBox(height: AppSizes.paddingL),
                  _buildControls(isPlaying, position, duration),
                  const SizedBox(height: AppSizes.paddingL),
                  _buildExtraControls(state),
                  const Spacer(),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: const EmptyState(
            title: '未在播放',
            subtitle: '请选择一个音频开始播放',
            icon: Icons.headphones,
          ),
        );
      },
    );
  }

  Widget _buildAlbumArt(MediaItem audio) {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppSizes.radiusXL),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 40,
            spreadRadius: 5,
          ),
        ],
      ),
      child: const Icon(
        Icons.headphones,
        size: 120,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildTrackInfo(MediaItem audio) {
    return Column(
      children: [
        Text(
          audio.name,
          style: AppTextStyles.headline,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSizes.paddingS),
        Text(
          audio.formattedDuration,
          style: AppTextStyles.body,
        ),
      ],
    );
  }

  Widget _buildProgressBar(Duration position, Duration duration) {
    final progress = duration.inMilliseconds > 0
        ? position.inMilliseconds / duration.inMilliseconds
        : 0.0;

    return Column(
      children: [
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.surfaceLight,
            thumbColor: AppColors.primary,
          ),
          child: Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: (value) {
              final newPosition = Duration(
                milliseconds: (value * duration.inMilliseconds).toInt(),
              );
              context.read<ListenBloc>().add(ListenSeekRequested(newPosition));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(position),
                style: AppTextStyles.caption,
              ),
              Text(
                _formatDuration(duration),
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(bool isPlaying, Duration position, Duration duration) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          iconSize: 48,
          icon: const Icon(Icons.skip_previous),
          color: AppColors.textPrimary,
          onPressed: () {
            context.read<ListenBloc>().add(ListenPlayPreviousRequested());
          },
        ),
        const SizedBox(width: AppSizes.paddingL),
        Container(
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppSizes.radiusXL),
          ),
          child: IconButton(
            iconSize: 64,
            icon: Icon(
              isPlaying ? Icons.pause : Icons.play_arrow,
            ),
            color: Colors.white,
            onPressed: () {
              if (isPlaying) {
                context.read<ListenBloc>().add(ListenPauseRequested());
              } else {
                context.read<ListenBloc>().add(ListenPlayRequested(
                      audio: _getCurrentAudio(context),
                    ));
              }
            },
          ),
        ),
        const SizedBox(width: AppSizes.paddingL),
        IconButton(
          iconSize: 48,
          icon: const Icon(Icons.skip_next),
          color: AppColors.textPrimary,
          onPressed: () {
            context.read<ListenBloc>().add(ListenPlayNextRequested());
          },
        ),
      ],
    );
  }

  Widget _buildExtraControls(ListenState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          icon: const Icon(Icons.timer),
          color: AppColors.textSecondary,
          onPressed: () => _showSleepTimerDialog(),
        ),
        IconButton(
          icon: const Icon(Icons.shuffle),
          color: AppColors.textSecondary,
          onPressed: () {
            context.read<ListenBloc>().add(
                  const ListenPlayModeChanged(PlayMode.shuffle),
                );
          },
        ),
        IconButton(
          icon: const Icon(Icons.repeat),
          color: AppColors.textSecondary,
          onPressed: () {
            context.read<ListenBloc>().add(
                  const ListenPlayModeChanged(PlayMode.loop),
                );
          },
        ),
      ],
    );
  }

  MediaItem _getCurrentAudio(BuildContext context) {
    final state = context.read<ListenBloc>().state;
    if (state is ListenPlaying) {
      return state.currentAudio;
    } else if (state is ListenPaused) {
      return state.currentAudio;
    }
    return MediaItem(
      id: '',
      name: 'Unknown',
      path: '',
      cloudFileId: '',
      type: MediaType.audio,
      size: 0,
      createdAt: DateTime.now(),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _showSleepTimerDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('定时关闭', style: AppTextStyles.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('15分钟后'),
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              title: const Text('30分钟后'),
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              title: const Text('1小时后'),
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              title: const Text('关闭定时'),
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPlaylistSheet(BuildContext context, ListenState state) {
    final playlist = state is ListenPlaying
        ? state.playlist
        : (state as ListenPaused).playlist;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('播放列表', style: AppTextStyles.title),
            const SizedBox(height: AppSizes.paddingM),
            Expanded(
              child: ListView.builder(
                itemCount: playlist.length,
                itemBuilder: (context, index) {
                  final audio = playlist[index];
                  final isCurrent = state is ListenPlaying
                      ? state.currentIndex == index
                      : (state as ListenPaused).currentIndex == index;

                  return ListTile(
                    leading: Icon(
                      isCurrent ? Icons.play_arrow : Icons.music_note,
                      color: isCurrent ? AppColors.primary : AppColors.textSecondary,
                    ),
                    title: Text(
                      audio.name,
                      style: AppTextStyles.body.copyWith(
                        color: isCurrent ? AppColors.primary : AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
