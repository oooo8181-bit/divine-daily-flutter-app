import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/daily_blessing.dart';
import '../models/god.dart';
import '../services/ai_quotes.dart';
import '../services/local_store.dart';
import '../services/notifications.dart';
import '../theme.dart';
import 'god_select.dart';

class GodHomeScreen extends StatefulWidget {
  const GodHomeScreen({required this.god, super.key});

  final God god;

  @override
  State<GodHomeScreen> createState() => _GodHomeScreenState();
}

class _GodHomeScreenState extends State<GodHomeScreen>
    with SingleTickerProviderStateMixin {
  final _ai = AiQuotesService();
  final _store = LocalStore();
  final _notifications = NotificationService();
  final _audioPlayer = AudioPlayer();

  late Future<DailyBlessing> _blessing;
  late final AnimationController _quoteController;
  bool _notificationsOn = false;
  bool _english = true;

  @override
  void initState() {
    super.initState();
    _blessing = _ai.dailyBlessing(widget.god);
    _quoteController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _loadNotificationState();
  }

  Future<void> _loadNotificationState() async {
    final enabled = await _store.getNotificationsEnabled();
    if (mounted) setState(() => _notificationsOn = enabled);
  }

  Future<void> _refresh() async {
    setState(() {
      _quoteController
        ..reset()
        ..forward();
      _blessing = _ai.dailyBlessing(widget.god, forceRefresh: true);
    });
  }

  Future<void> _toggleNotifications(bool value) async {
    setState(() => _notificationsOn = value);
    await _store.saveNotificationsEnabled(value);
    if (value) {
      await _notifications.enableDailyReminders(godName: widget.god.name);
      final blessing = await _blessing;
      await _notifications.showInstantBlessing(
        godName: widget.god.name,
        line: blessing.quoteEnglish,
      );
    } else {
      await _notifications.cancelDailyReminders();
    }
  }

  Future<void> _playMantra() async {
    try {
      final sourcePath = widget.god.audio.replaceFirst('assets/', '');
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(sourcePath));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add mantra MP3 files in assets/audio to play audio.')),
      );
    }
  }

  Future<void> _changeGod() async {
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const GodSelectScreen()),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _quoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<DailyBlessing>(
        future: _blessing,
        builder: (context, snapshot) {
          final blessing = snapshot.data;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 330,
                  pinned: true,
                  title: Text('${widget.god.emoji} ${widget.god.name}'),
                  actions: [
                    IconButton(
                      tooltip: 'Change',
                      onPressed: _changeGod,
                      icon: const Icon(Icons.swap_horiz),
                    ),
                    IconButton(
                      tooltip: 'Refresh',
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (blessing?.imageUrl != null)
                          CachedNetworkImage(
                            imageUrl: blessing!.imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, _) =>
                                const ColoredBox(color: DivineTheme.blue),
                            errorWidget: (context, _, __) =>
                                const ColoredBox(color: DivineTheme.blue),
                          )
                        else
                          const ColoredBox(color: DivineTheme.blue),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, DivineTheme.deepBlue],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 28,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                blessing?.title ?? 'Preparing today\'s blessing...',
                                style: const TextStyle(
                                  color: DivineTheme.gold,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.god.mantra,
                                style: const TextStyle(
                                  color: DivineTheme.ivory,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(
                      [
                        _NotificationTile(
                          enabled: _notificationsOn,
                          onChanged: _toggleNotifications,
                        ),
                        const SizedBox(height: 14),
                        if (snapshot.connectionState == ConnectionState.waiting)
                          const SizedBox(
                            height: 180,
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (snapshot.hasError)
                          _ErrorPanel(onRetry: _refresh)
                        else if (blessing != null)
                          _BlessingPanel(
                            blessing: blessing,
                            english: _english,
                            onLanguageChanged: (value) => setState(() => _english = value),
                            onShare: () => Share.share(blessing.shareText),
                            onAudio: _playMantra,
                            controller: _quoteController,
                          ),
                        const SizedBox(height: 14),
                        _PrayerTimesPanel(god: widget.god),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.enabled, required this.onChanged});

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        value: enabled,
        onChanged: onChanged,
        activeThumbColor: DivineTheme.gold,
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: const Text('6 AM, 9 AM, 12 PM, 6 PM, 9 PM IST'),
        secondary: const Icon(Icons.notifications_active, color: DivineTheme.gold),
      ),
    );
  }
}

class _BlessingPanel extends StatelessWidget {
  const _BlessingPanel({
    required this.blessing,
    required this.english,
    required this.onLanguageChanged,
    required this.onShare,
    required this.onAudio,
    required this.controller,
  });

  final DailyBlessing blessing;
  final bool english;
  final ValueChanged<bool> onLanguageChanged;
  final VoidCallback onShare;
  final VoidCallback onAudio;
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final quote = english ? blessing.quoteEnglish : blessing.quoteHindi;
    return FadeTransition(
      opacity: CurvedAnimation(parent: controller, curve: Curves.easeOut),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('English')),
                      ButtonSegment(value: false, label: Text('Hindi')),
                    ],
                    selected: {english},
                    onSelectionChanged: (value) => onLanguageChanged(value.first),
                  ),
                  const Spacer(),
                  IconButton.filledTonal(
                    tooltip: 'Play mantra',
                    onPressed: onAudio,
                    icon: const Icon(Icons.play_arrow),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Share',
                    onPressed: onShare,
                    icon: const Icon(Icons.share),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  quote,
                  key: ValueKey<String>(quote),
                  style: const TextStyle(
                    color: DivineTheme.gold,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                blessing.story,
                style: const TextStyle(
                  color: DivineTheme.ivory,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrayerTimesPanel extends StatelessWidget {
  const _PrayerTimesPanel({required this.god});

  final God god;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('6:00 AM', 'Mantra'),
      ('9:00 AM', 'Story'),
      ('12:00 PM', 'Reminder'),
      ('6:00 PM', 'Prayer'),
      ('9:00 PM', 'Peace'),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${god.name} Prayer Times India',
              style: const TextStyle(
                color: DivineTheme.gold,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    SizedBox(
                      width: 88,
                      child: Text(
                        row.$1,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Expanded(child: Text(row.$2)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Icon(Icons.cloud_off, color: DivineTheme.gold, size: 42),
            const SizedBox(height: 10),
            const Text('Could not load today\'s blessing.'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
