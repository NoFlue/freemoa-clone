import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:web_server_project/models/domain_models.dart';

import '../core/theme/app_colors.dart';
import '../state/app_scope.dart';

class PageFrame extends StatelessWidget {
  const PageFrame({
    required this.child,
    this.title,
    this.actions = const [],
    super.key,
  });

  final Widget child;
  final String? title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    final compact = MediaQuery.sizeOf(context).width < 620;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: InkWell(
          onTap: () => context.go('/projects'),
          child: Text(
            compact ? 'Freemoa' : title ?? 'Freemoa',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        actions: [
          if (compact) ...[
            if (state.currentUser.role == UserRole.client)
              IconButton(
                tooltip: '프로젝트 의뢰',
                onPressed: () => context.go('/projects/new'),
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: AppColors.primary,
                ),
              ),
            IconButton(
              tooltip: '${state.currentUser.role.label} 마이페이지',
              onPressed: () => context.go('/mypage'),
              icon: const Icon(Icons.person_outline, color: AppColors.primary),
            ),
            IconButton(
              tooltip: '로그아웃',
              onPressed: () async {
                await AppScope.read(context).logout();
                if (context.mounted) {
                  context.go('/');
                }
              },
              icon: const Icon(Icons.logout, color: AppColors.primary),
            ),
          ] else ...[
            if (state.currentUser.role == UserRole.client)
              TextButton.icon(
                onPressed: () => context.go('/projects/new'),
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('프로젝트 의뢰'),
              ),
            TextButton.icon(
              onPressed: () => context.go('/mypage'),
              icon: const Icon(Icons.person_outline),
              label: Text('${state.currentUser.role.label} 마이페이지'),
            ),
            TextButton.icon(
              onPressed: () async {
                await AppScope.read(context).logout();
                if (context.mounted) {
                  context.go('/');
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('로그아웃'),
            ),
          ],
          const SizedBox(width: 8),
          ...actions,
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (state.isLoading) const LinearProgressIndicator(minHeight: 2),
            if (state.apiMessage != null)
              _ApiMessageBanner(message: state.apiMessage!),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _ApiMessageBanner extends StatelessWidget {
  const _ApiMessageBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primarySoft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: '메시지 닫기',
              onPressed: () => AppScope.read(context).clearApiMessage(),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}

class CenteredContent extends StatelessWidget {
  const CenteredContent({required this.child, this.maxWidth = 1180, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
