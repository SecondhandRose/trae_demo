import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import '../../../core/constants/app_theme.dart';
import '../../../domain/entities/media_item.dart';
import '../../blocs/player/player_bloc.dart';
import '../../widgets/common/common.dart';

class VideoPlayerPageTv extends StatefulWidget {
  final MediaItem video;

  const VideoPlayerPageTv({
    super.key,
    required this.video,
  });

  @override
  State<VideoPlayerPageTv> createState() => _VideoPlayerPageTvState();
}

class _VideoPlayerPageTvState extends State<VideoPlayerPageTv> {
  late PlayerBloc _playerBloc;
  VideoPlayerController? _controller;
  bool _showControls = true;
  bool _isFullscreen = false;

  @override
  void initState() {
    super.initState();
    _playerBloc = PlayerBloc();
    _playerBloc.add(PlayerInitializeRequested(video: widget.video));
  }

  @override
  void dispose() {
    _playerBloc.add(PlayerDisposeRequested());
    _playerBloc.close();
    _controller?.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _playerBloc,
      child: BlocConsumer<PlayerBloc, PlayerState>(
        listener: (context, state) {
          if (state is PlayerCompleted) {
            _showCompletionDialog(state.video);
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: GestureDetector(
              onTap: _toggleControls,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildVideoPlayer(state),
                  if (_showControls) _buildControls(state),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVideoPlayer(PlayerState state) {
    if (state is PlayerLoading) {
      return const Center(
        child: LoadingIndicator(message: '加载中...'),
      );
    }

    if (state is PlayerError) {
      return Center(
        child: ErrorDisplay(
          message: state.message,
          onRetry: () {
            _playerBloc.add(PlayerInitializeRequested(video: widget.video));
          },
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return _buildVideoPlayerUI(state);
    }

    return Center(
      child: AspectRatio(
        aspectRatio: _controller!.value.aspectRatio,
        child: VideoPlayer(_controller!),
      ),
    );
  }

  Widget _buildVideoPlayerUI(PlayerState state) {
    final demoUrl = 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4';

    return FutureBuilder(
      future: _initializeVideoController(demoUrl),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: LoadingIndicator(message: '加载视频...'),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: ErrorDisplay(
              message: '视频加载失败',
              onRetry: () {
                _initializeVideoController(demoUrl);
              },
            ),
          );
        }

        if (_controller != null && _controller!.value.isInitialized) {
          return GestureDetector(
            onTap: _toggleControls,
            child: Center(
              child: AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!),
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Future<void> _initializeVideoController(String url) async {
    if (_controller != null) return;

    _controller = VideoPlayerController.networkUrl(Uri.parse(url));

    try {
      await _controller!.initialize();
      _controller!.addListener(_videoListener);
      _controller!.play();
      setState(() {});
    } catch (e) {
      debugPrint('Video initialization error: $e');
    }
  }

  void _videoListener() {
    if (_controller == null) return;

    if (_controller!.value.hasError) {
      setState(() {});
      return;
    }

    if (_controller!.value.position >= _controller!.value.duration &&
        _controller!.value.duration > Duration.zero) {
      _playerBloc.add(PlayerCompleted());
    }

    setState(() {});
  }

  Widget _buildControls(PlayerState state) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.7),
            Colors.transparent,
            Colors.transparent,
            Colors.black.withOpacity(0.7),
          ],
          stops: const [0.0, 0.2, 0.8, 1.0],
        ),
      ),
      child: Column(
        children: [
          _buildTopBar(),
          const Spacer(),
          _buildCenterControls(),
          const Spacer(),
          _buildBottomBar(state),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: AppSizes.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.video.name,
                    style: AppTextStyles.title.copyWith(color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.video.formattedDuration,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: () {
                _controller?.seekTo(Duration.zero);
                _controller?.play();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          iconSize: 48,
          icon: const Icon(Icons.replay_10, color: Colors.white),
          onPressed: () {
            final newPosition = _controller!.value.position - const Duration(seconds: 10);
            _controller!.seekTo(newPosition < Duration.zero ? Duration.zero : newPosition);
          },
        ),
        const SizedBox(width: AppSizes.paddingXL),
        IconButton(
          iconSize: 72,
          icon: Icon(
            _controller?.value.isPlaying ?? false ? Icons.pause_circle_filled : Icons.play_circle_filled,
            color: Colors.white,
          ),
          onPressed: () {
            if (_controller?.value.isPlaying ?? false) {
              _controller?.pause();
            } else {
              _controller?.play();
            }
            setState(() {});
          },
        ),
        const SizedBox(width: AppSizes.paddingXL),
        IconButton(
          iconSize: 48,
          icon: const Icon(Icons.forward_10, color: Colors.white),
          onPressed: () {
            final newPosition = _controller!.value.position + const Duration(seconds: 10);
            final maxPosition = _controller!.value.duration;
            _controller!.seekTo(newPosition > maxPosition ? maxPosition : newPosition);
          },
        ),
      ],
    );
  }

  Widget _buildBottomBar(PlayerState state) {
    final position = _controller?.value.position ?? Duration.zero;
    final duration = _controller?.value.duration ?? Duration.zero;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  _formatDuration(position),
                  style: AppTextStyles.caption.copyWith(color: Colors.white),
                ),
                const Spacer(),
                Text(
                  _formatDuration(duration),
                  style: AppTextStyles.caption.copyWith(color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingS),
            SliderTheme(
              data: SliderThemeData(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                activeTrackColor: AppColors.primary,
                inactiveTrackColor: Colors.white30,
                thumbColor: AppColors.primary,
                overlayColor: AppColors.primary.withOpacity(0.3),
              ),
              child: Slider(
                value: duration.inMilliseconds > 0
                    ? position.inMilliseconds / duration.inMilliseconds
                    : 0,
                onChanged: (value) {
                  final newPosition = Duration(
                    milliseconds: (value * duration.inMilliseconds).toInt(),
                  );
                  _controller?.seekTo(newPosition);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _showCompletionDialog(MediaItem video) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.success),
            const SizedBox(width: AppSizes.paddingS),
            Text('观看完成', style: AppTextStyles.title),
          ],
        ),
        content: Text(
          '恭喜！您已完成 "${video.name}" 的观看。\n音频已添加到熏听列表，可以在手机端继续学习。',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('返回'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _controller?.seekTo(Duration.zero);
              _controller?.play();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('再看一遍'),
          ),
        ],
      ),
    );
  }
}
