import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../config/environment.dart';
import '../../../core/di/di.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../auth/data/auth_api.dart';
import '../../auth/store/auth_store.dart';
import '../../calendar/view/calendar_connection.dart';
import '../../chat/store/chat_store.dart';
import '../../memories/store/memory_store.dart';
import '../../outlook/view/outlook_connection.dart';
import '../../place/view/place_tile.dart';

/// Memory and access settings, account, and (in dev) the screen preview.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<bool> _confirm(
    BuildContext context,
    String title,
    String body,
    String action,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(title, style: AppText.cardTitle.copyWith(fontSize: 18)),
        content: Text(body, style: AppText.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(
              action,
              style: const TextStyle(color: AppColors.crimson),
            ),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  void _snack(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String done,
  ) async {
    try {
      await action();
      if (context.mounted) _snack(context, done);
    } on ApiException catch (e) {
      if (context.mounted) _snack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthStore>();
    final user = auth.user;
    final config = Environment.config;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(title.toUpperCase(), style: AppText.eyebrow),
    );
    Widget tile(
      String title, {
      String? subtitle,
      VoidCallback? onTap,
      bool danger = false,
      IconData? icon,
    }) => ListTile(
      minTileHeight: 52,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: icon == null
          ? null
          : Icon(
              icon,
              color: danger ? AppColors.crimson : AppColors.secondaryText,
            ),
      title: Text(
        title,
        style: AppText.body.copyWith(
          fontSize: 16,
          color: danger ? AppColors.crimson : null,
        ),
      ),
      subtitle: subtitle == null ? null : Text(subtitle, style: AppText.meta),
      onTap: onTap,
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        title: Text('Memory and access', style: AppText.title),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          section('Account'),
          tile(
            user?.name ?? 'Signed in with Google',
            subtitle: user?.email,
            icon: Icons.account_circle_outlined,
          ),
          section('Memory'),
          tile(
            'What Chingu remembers',
            icon: Icons.favorite_border_rounded,
            onTap: () => context.push(AppRoutes.memories),
          ),
          const _PauseMemoryTile(),
          const PlaceTile(),
          tile(
            'Forget everything',
            icon: Icons.auto_delete_outlined,
            danger: true,
            onTap: () async {
              if (await _confirm(
                context,
                'Forget everything?',
                'Chingu will forget every memory you saved. Your chats stay.',
                'Forget all',
              )) {
                if (!context.mounted) return;
                await _run(
                  context,
                  getIt<MemoryStore>().forgetAll,
                  'All memories forgotten.',
                );
              }
            },
          ),
          tile(
            'Delete all chats and memories',
            icon: Icons.delete_outline_rounded,
            danger: true,
            onTap: () async {
              if (await _confirm(
                context,
                'Delete all chats and memories?',
                'This can’t be undone. Your account stays.',
                'Delete',
              )) {
                if (!context.mounted) return;
                await _run(context, () async {
                  await getIt<MemoryStore>().deleteAllData();
                  getIt<ChatStore>().reset();
                }, 'Chats and memories deleted.');
              }
            },
          ),
          section('Connected apps'),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 8, 4),
            child: CalendarConnection(),
          ),
          if (config.microsoftClientId.isNotEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 8, 4),
              child: OutlookConnection(),
            ),
          if (config.showPrototypeTour) ...[
            section('Coming soon'),
            tile(
              'Preview upcoming screens',
              subtitle:
                  'Movie picks, calendar, walk, dinner and grocery screens',
              icon: Icons.slideshow_outlined,
              onTap: () => context.push(AppRoutes.preview),
            ),
          ],
          section('Account actions'),
          tile(
            'Sign out',
            icon: Icons.logout_rounded,
            onTap: () async {
              await auth.signOut();
              if (context.mounted) context.go(AppRoutes.signIn);
            },
          ),
          tile(
            'Delete my Chingu account',
            icon: Icons.person_remove_outlined,
            danger: true,
            onTap: () async {
              if (await _confirm(
                context,
                'Delete your Chingu account?',
                'Your account, chats and memories will be deleted and you’ll be signed out everywhere.',
                'Delete account',
              )) {
                try {
                  await auth.deleteAccount();
                  if (context.mounted) context.go(AppRoutes.signIn);
                } on ApiException catch (e) {
                  if (context.mounted) _snack(context, e.message);
                }
              }
            },
          ),
          section('Help and legal'),
          for (final (title, slug, icon) in _pages)
            tile(
              title,
              icon: icon,
              onTap: () => launchUrl(
                Uri.parse('https://chinguai.com/pages/$slug'),
                mode: LaunchMode.externalApplication,
              ),
            ),
          section('About'),
          _HealthTile(env: config.name, baseUrl: config.baseUrl),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// The site's help and legal pages (chinguai.com footer).
const _pages = [
  ('How Chingu works', 'how-chingu-works', Icons.help_outline_rounded),
  ('FAQ', 'faq', Icons.quiz_outlined),
  ('AI, trust and safety', 'trust-safety', Icons.verified_user_outlined),
  ('Contact and support', 'contact-support', Icons.support_agent_rounded),
  ('Accessibility', 'accessibility', Icons.accessibility_new_rounded),
  ('Privacy policy', 'privacy', Icons.privacy_tip_outlined),
  ('Terms of service', 'terms', Icons.description_outlined),
];

class _HealthTile extends StatefulWidget {
  const _HealthTile({required this.env, required this.baseUrl});
  final String env;
  final String baseUrl;

  @override
  State<_HealthTile> createState() => _HealthTileState();
}

class _HealthTileState extends State<_HealthTile> {
  String? _status;

  Future<void> _check() async {
    setState(() => _status = 'Checking…');
    try {
      final h = await getIt<AuthApi>().health();
      final data = h['status'] ?? h;
      setState(
        () => _status = 'Server: $data · model ${h['chatModel'] ?? '?'}',
      );
    } on ApiException catch (e) {
      setState(() => _status = e.message);
    }
  }

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    leading: const Icon(
      Icons.info_outline_rounded,
      color: AppColors.secondaryText,
    ),
    title: Text(
      'Chingu 0.1 · ${widget.env}',
      style: AppText.body.copyWith(fontSize: 16),
    ),
    subtitle: Text(
      _status ?? '${widget.baseUrl}\nTap to check the server',
      style: AppText.meta,
    ),
    isThreeLine: _status == null,
    onTap: _check,
  );
}

/// "Pause memory": Chingu stops asking to remember things and stops using
/// what it remembers until it's turned back on. Nothing is deleted.
class _PauseMemoryTile extends StatefulWidget {
  const _PauseMemoryTile();

  @override
  State<_PauseMemoryTile> createState() => _PauseMemoryTileState();
}

class _PauseMemoryTileState extends State<_PauseMemoryTile> {
  final store = getIt<MemoryStore>();

  @override
  void initState() {
    super.initState();
    store.loadSettings();
  }

  @override
  Widget build(BuildContext context) => Observer(
    builder: (_) => SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      secondary: const Icon(
        Icons.pause_circle_outline_rounded,
        color: AppColors.secondaryText,
      ),
      title: Text('Pause memory', style: AppText.body.copyWith(fontSize: 16)),
      subtitle: Text(
        store.paused
            ? 'Chingu won’t ask to remember things or use what it knows. Saved memories stay.'
            : 'Stop asking to remember things for a while. Nothing is deleted.',
        style: AppText.meta,
      ),
      value: store.paused,
      onChanged: store.pauseBusy
          ? null
          : (v) async {
              try {
                await store.setPaused(v);
              } on ApiException catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(e.message)));
                }
              }
            },
    ),
  );
}
