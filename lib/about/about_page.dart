import 'package:flutter/material.dart';

import '../core/features.dart';
import '../theme/app_theme.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({
    super.key,
    required this.apiBaseUrl,
    required this.username,
    required this.userId,
  });

  final String apiBaseUrl;
  final String username;
  final String userId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('关于')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  'assets/branding/ling_icon.png',
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 2),
                    Text(
                      'Ling Agent',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                        color: AppTheme.ink,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '和绫一起，把话慢慢说完。',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppTheme.muted,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '2.3.1',
                      style: TextStyle(fontSize: 11, color: AppTheme.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          _AboutSection(
            title: '当前连接',
            children: [
              _AboutTile(icon: Icons.link, title: '后端地址', value: apiBaseUrl),
              _AboutTile(
                icon: Icons.person_outline,
                title: '当前用户',
                value: username,
              ),
              _AboutTile(
                icon: Icons.badge_outlined,
                title: '用户 ID',
                value: userId,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _AboutSection(
            title: '功能',
            children: [
              _AboutTile(
                icon: Icons.chat_bubble_outline,
                title: '对话',
                value: AppFeatures.asrEnabled ? '文本、图片、语音输入' : '文本与图片',
              ),
              const _AboutTile(
                icon: Icons.bookmark_border,
                title: '记忆',
                value: '查看和清空当前用户的长期记忆',
              ),
              if (AppFeatures.realtimeVoiceEnabled)
                const _AboutTile(
                  icon: Icons.graphic_eq,
                  title: '实时语音',
                  value: '流式语音通话',
                ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            '数据会发送到你配置的 Ling Agent 后端处理。请只连接你信任的服务。',
            style: TextStyle(fontSize: 12, height: 1.6, color: AppTheme.muted),
          ),
        ],
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.muted,
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _AboutTile extends StatelessWidget {
  const _AboutTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                ),
                const SizedBox(height: 2),
                SelectableText(
                  value.isEmpty ? '未设置' : value,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
