import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_theme.dart';
import '../../../domain/entities/media_item.dart';
import '../../blocs/cloud/cloud_bloc.dart';
import '../../blocs/listen/listen_bloc.dart';
import '../../widgets/common/common.dart';
import '../../widgets/phone/phone.dart';

class HomePagePhone extends StatefulWidget {
  const HomePagePhone({super.key});

  @override
  State<HomePagePhone> createState() => _HomePagePhoneState();
}

class _HomePagePhoneState extends State<HomePagePhone> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _HomeTab(),
          _ListenTab(),
          _SettingsTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.video_library),
            label: '视频',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.headphones),
            label: '熏听',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: '设置',
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  @override
  void initState() {
    super.initState();
    context.read<CloudBloc>().add(const CloudLoadFilesRequested());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: BlocBuilder<CloudBloc, CloudState>(
              builder: (context, state) {
                if (state is CloudLoading) {
                  return const LoadingIndicator(message: '加载中...');
                }

                if (state is CloudError) {
                  return ErrorDisplay(
                    message: state.message,
                    onRetry: () {
                      context.read<CloudBloc>().add(const CloudLoadFilesRequested());
                    },
                  );
                }

                if (state is CloudLoaded) {
                  final videos = state.files.where((f) => f.isVideo).toList();

                  if (videos.isEmpty) {
                    return const EmptyState(
                      title: '暂无视频',
                      subtitle: '请先在TV端添加视频资源',
                      icon: Icons.video_library_outlined,
                    );
                  }

                  return _buildVideoList(videos);
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingS),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
            child: const Icon(
              Icons.headphones,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Text(
            '熏听宝',
            style: AppTextStyles.title,
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () {
              context.read<CloudBloc>().add(CloudRefreshRequested());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildVideoList(List<MediaItem> videos) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        return _VideoListCard(
          video: video,
          onListenTap: () => _addToListenList(video),
        );
      },
    );
  }

  void _addToListenList(MediaItem video) {
    final audioItem = MediaItem(
      id: '${video.id}_audio',
      name: video.name.replaceAll('.mp4', '.mp3').replaceAll('.mkv', '.mp3'),
      path: video.path,
      cloudFileId: video.cloudFileId,
      type: MediaType.audio,
      size: video.size ~/ 10,
      duration: video.duration,
      createdAt: video.createdAt,
    );

    context.read<ListenBloc>().add(
          ListenAddToListRequested(audio: audioItem),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已添加到熏听列表'),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _VideoListCard extends StatelessWidget {
  final MediaItem video;
  final VoidCallback onListenTap;

  const _VideoListCard({
    required this.video,
    required this.onListenTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: InkWell(
        onTap: onListenTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          child: Row(
            children: [
              Container(
                width: 80,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: const Icon(
                  Icons.video_library,
                  color: AppColors.textHint,
                  size: 32,
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.name,
                      style: AppTextStyles.subtitle,
                      maxLines: 2,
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
                          video.formattedDuration,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: onListenTap,
                icon: const Icon(Icons.headphones, size: 18),
                label: const Text('加入熏听'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingM,
                    vertical: AppSizes.paddingS,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListenTab extends StatelessWidget {
  const _ListenTab();

  @override
  Widget build(BuildContext context) {
    return const ListenListPage();
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('设置', style: AppTextStyles.headline),
            const SizedBox(height: AppSizes.paddingL),
            ListTile(
              leading: const Icon(Icons.cloud, color: AppColors.primary),
              title: const Text('连接网盘'),
              subtitle: const Text('管理网盘连接'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            const Divider(color: AppColors.divider),
            ListTile(
              leading: const Icon(Icons.sync, color: AppColors.secondary),
              title: const Text('同步设置'),
              subtitle: const Text('管理数据同步'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            const Divider(color: AppColors.divider),
            ListTile(
              leading: const Icon(Icons.info_outline, color: AppColors.textSecondary),
              title: const Text('关于我们'),
              subtitle: const Text('版本 1.0.0'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
