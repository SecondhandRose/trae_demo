import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_theme.dart';
import '../../../domain/entities/media_item.dart';
import '../../blocs/cloud/cloud_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../widgets/common/common.dart';
import '../../widgets/tv/tv.dart';
import 'video_player_page_tv.dart';

class HomePageTv extends StatefulWidget {
  const HomePageTv({super.key});

  @override
  State<HomePageTv> createState() => _HomePageTvState();
}

class _HomePageTvState extends State<HomePageTv> {
  final FocusNode _gridFocusNode = FocusNode();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<CloudBloc>().add(const CloudLoadFilesRequested());
  }

  @override
  void dispose() {
    _gridFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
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
                    if (state.allItems.isEmpty) {
                      return EmptyState(
                        title: '暂无资源',
                        subtitle: '请先连接网盘并同步资源',
                        icon: Icons.folder_off,
                        action: ElevatedButton.icon(
                          onPressed: () => _showCloudDialog(),
                          icon: const Icon(Icons.cloud),
                          label: const Text('连接网盘'),
                        ),
                      );
                    }

                    return _buildMediaGrid(state);
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppSizes.radiusL),
            ),
            child: const Icon(
              Icons.headphones,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '熏听宝',
                style: AppTextStyles.headline,
              ),
              Text(
                '英语启蒙熏听工具',
                style: AppTextStyles.caption,
              ),
            ],
          ),
          const Spacer(),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthCloudConnected) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingM,
                    vertical: AppSizes.paddingS,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_done,
                        color: AppColors.success,
                        size: 20,
                      ),
                      const SizedBox(width: AppSizes.paddingS),
                      Text(
                        state.connection.displayName,
                        style: AppTextStyles.body.copyWith(color: AppColors.success),
                      ),
                    ],
                  ),
                );
              }
              return TextButton.icon(
                onPressed: () => _showCloudDialog(),
                icon: const Icon(Icons.cloud_off),
                label: const Text('连接网盘'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                ),
              );
            },
          ),
          const SizedBox(width: AppSizes.paddingM),
          IconButton(
            icon: const Icon(Icons.refresh),
            color: AppColors.textSecondary,
            onPressed: () {
              context.read<CloudBloc>().add(CloudRefreshRequested());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMediaGrid(CloudLoaded state) {
    final allItems = state.allItems;

    return Focus(
      focusNode: _gridFocusNode,
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) {
          final crossAxisCount = 4;
          final maxIndex = allItems.length - 1;

          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            _selectedIndex = (_selectedIndex + 1).clamp(0, maxIndex);
            setState(() {});
            return KeyEventResult.handled;
          } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            _selectedIndex = (_selectedIndex - 1).clamp(0, maxIndex);
            setState(() {});
            return KeyEventResult.handled;
          } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            _selectedIndex = (_selectedIndex + crossAxisCount).clamp(0, maxIndex);
            setState(() {});
            return KeyEventResult.handled;
          } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
            _selectedIndex = (_selectedIndex - crossAxisCount).clamp(0, maxIndex);
            setState(() {});
            return KeyEventResult.handled;
          } else if (event.logicalKey == LogicalKeyboardKey.enter) {
            _onItemSelected(allItems[_selectedIndex]);
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: GridView.builder(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: AppSizes.paddingL,
          crossAxisSpacing: AppSizes.paddingL,
          childAspectRatio: 280 / 200,
        ),
        itemCount: allItems.length,
        itemBuilder: (context, index) {
          final item = allItems[index];
          return TvMediaCard(
            media: item,
            isSelected: index == _selectedIndex,
            onTap: () => _onItemSelected(item),
          );
        },
      ),
    );
  }

  void _onItemSelected(MediaItem item) {
    if (item.isFolder) {
      context.read<CloudBloc>().add(
            CloudNavigateToFolder(folderId: item.cloudFileId),
          );
    } else if (item.isVideo) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => VideoPlayerPageTv(video: item),
        ),
      );
    }
  }

  void _showCloudDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          '连接网盘',
          style: AppTextStyles.title,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.cloud, color: AppColors.primary),
              title: const Text('百度网盘'),
              subtitle: const Text('连接您的百度网盘账号'),
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            const Divider(color: AppColors.divider),
            ListTile(
              leading: const Icon(Icons.storage, color: AppColors.secondary),
              title: const Text('WebDAV'),
              subtitle: const Text('连接其他网盘服务'),
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
        ],
      ),
    );
  }
}
