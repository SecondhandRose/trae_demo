import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_theme.dart';
import '../../../domain/entities/media_item.dart';
import '../../blocs/listen/listen_bloc.dart';
import '../../widgets/common/common.dart';
import '../../widgets/phone/phone.dart';

class ListenListPage extends StatefulWidget {
  const ListenListPage({super.key});

  @override
  State<ListenListPage> createState() => _ListenListPageState();
}

class _ListenListPageState extends State<ListenListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<ListenBloc>().add(ListenLoadRequested());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          '熏听列表',
          style: AppTextStyles.title,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () {
              context.read<ListenBloc>().add(ListenLoadRequested());
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: '待熏听'),
            Tab(text: '已完成'),
          ],
        ),
      ),
      body: BlocBuilder<ListenBloc, ListenState>(
        builder: (context, state) {
          if (state is ListenLoading) {
            return const LoadingIndicator(message: '加载中...');
          }

          if (state is ListenError) {
            return ErrorDisplay(
              message: state.message,
              onRetry: () {
                context.read<ListenBloc>().add(ListenLoadRequested());
              },
            );
          }

          if (state is ListenLoaded) {
            return TabBarView(
              controller: _tabController,
              children: [
                _buildAudioList(
                  state.pendingList,
                  isCompleted: false,
                  emptyMessage: '暂无待熏听内容',
                  emptySubtitle: '在TV端观看视频后，音频会自动添加到此处',
                ),
                _buildAudioList(
                  state.completedList,
                  isCompleted: true,
                  emptyMessage: '暂无已完成内容',
                  emptySubtitle: '完成熏听后，已完成的内容会显示在这里',
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildAudioList(
    List<MediaItem> audios, {
    required bool isCompleted,
    required String emptyMessage,
    required String emptySubtitle,
  }) {
    if (audios.isEmpty) {
      return EmptyState(
        title: emptyMessage,
        subtitle: emptySubtitle,
        icon: isCompleted ? Icons.check_circle_outline : Icons.headphones_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingM),
      itemCount: audios.length,
      itemBuilder: (context, index) {
        final audio = audios[index];
        return BlocBuilder<ListenBloc, ListenState>(
          builder: (context, state) {
            final isPlaying = state is ListenPlaying &&
                state.currentAudio.id == audio.id;
            final isPaused = state is ListenPaused &&
                state.currentAudio.id == audio.id;

            return PhoneAudioCard(
              audio: audio,
              isPlaying: isPlaying || isPaused,
              isCompleted: isCompleted,
              onTap: () {
                if (isPlaying) {
                  context.read<ListenBloc>().add(ListenPauseRequested());
                } else {
                  context.read<ListenBloc>().add(
                        ListenPlayRequested(audio: audio),
                      );
                }
              },
              onDelete: () => _showDeleteDialog(audio),
            );
          },
        );
      },
    );
  }

  void _showDeleteDialog(MediaItem audio) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('删除音频', style: AppTextStyles.title),
        content: Text(
          '确定要从熏听列表中删除 "${audio.name}" 吗？',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ListenBloc>().add(
                    ListenRemoveFromListRequested(audioId: audio.id),
                  );
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
