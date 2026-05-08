import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/god.dart';
import '../services/god_images.dart';
import '../services/god_repository.dart';
import '../services/local_store.dart';
import '../theme.dart';
import 'god_home.dart';

class GodSelectScreen extends StatefulWidget {
  const GodSelectScreen({super.key});

  @override
  State<GodSelectScreen> createState() => _GodSelectScreenState();
}

class _GodSelectScreenState extends State<GodSelectScreen> {
  late final Future<List<God>> _gods;

  @override
  void initState() {
    super.initState();
    _gods = GodRepository().loadGods();
  }

  Future<void> _select(God god) async {
    await LocalStore().saveSelectedGodId(god.id);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => GodHomeScreen(god: god)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<God>>(
          future: _gods,
          builder: (context, snapshot) {
            final gods = snapshot.data ?? [];
            if (gods.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Choose Your Daily Blessing',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: DivineTheme.gold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Hindu, Muslim, and Christian devotional cards for India',
                          style: TextStyle(
                            color: DivineTheme.ivory.withValues(alpha: 0.78),
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverGrid.builder(
                    itemCount: gods.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      return GodCard(god: gods[index], onTap: () => _select(gods[index]));
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class GodCard extends StatelessWidget {
  const GodCard({required this.god, required this.onTap, super.key});

  final God god;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FutureBuilder<String>(
              future: GodImagesService().imageFor(god),
              builder: (context, snapshot) {
                final url = snapshot.data;
                if (url == null) {
                  return const ColoredBox(color: DivineTheme.blue);
                }
                return CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  placeholder: (context, _) => const ColoredBox(color: DivineTheme.blue),
                  errorWidget: (context, _, __) => const ColoredBox(color: DivineTheme.blue),
                );
              },
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xDD071728)],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(god.emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(height: 4),
                  Text(
                    god.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: DivineTheme.gold,
                    ),
                  ),
                  Text(
                    god.religion,
                    style: TextStyle(
                      color: DivineTheme.ivory.withValues(alpha: 0.82),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
