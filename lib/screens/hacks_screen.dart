import 'package:flutter/material.dart';

import '../data/models/models.dart';
import '../state/app_state.dart';
import '../widgets/cards.dart';

const List<String> _filters = <String>[
  'All',
  'Kitchen',
  'Cleaning',
  'Storage',
  'Money Saving',
  'Saved',
];

int _dayOfYear(DateTime date) =>
    date.difference(DateTime(date.year)).inDays + 1;

LifeHack? _dailyHack(List<LifeHack> hacks, DateTime now) {
  if (hacks.isEmpty) return null;
  return hacks[_dayOfYear(now) % hacks.length];
}

class HacksScreen extends StatefulWidget {
  const HacksScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HacksScreen> createState() => _HacksScreenState();
}

class _HacksScreenState extends State<HacksScreen> {
  String _filter = 'All';
  int _page = 0;

  List<LifeHack> _filtered(List<LifeHack> hacks) {
    if (_filter == 'All') return hacks;
    if (_filter == 'Saved') {
      return hacks.where((hack) => hack.isSaved).toList(growable: false);
    }
    return hacks
        .where((hack) => hack.category == _filter)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final state = widget.state;
        final daily = _dailyHack(state.hacks, DateTime.now());
        final list = _filtered(state.hacks);
        final page = list.isEmpty ? 0 : _page.clamp(0, list.length - 1);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionTitle(title: 'Daily Hack'),
            if (daily == null)
              const EmptyState(
                icon: Icons.lightbulb_outline,
                message: 'No hacks available yet.',
              )
            else
              BigCard(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            daily.category.toUpperCase(),
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        _SaveButton(
                          isSaved: daily.isSaved,
                          onPressed: () =>
                              state.toggleHackSaved(daily.id),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      daily.title,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      daily.tipBody,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            const SectionTitle(title: 'Browse Hacks'),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final category in _filters) ...[
                    FilterChip(
                      label: Text(category),
                      selected: _filter == category,
                      onSelected: (_) => setState(() {
                        _filter = category;
                        _page = 0;
                      }),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (list.isEmpty)
              const EmptyState(
                icon: Icons.bookmark_border,
                message: 'No hacks in this category yet.',
              )
            else ...[
              SizedBox(
                height: 260,
                child: PageView.builder(
                  key: ValueKey<String>(_filter),
                  itemCount: list.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _HackCard(
                      hack: list[index],
                      onToggleSave: () =>
                          state.toggleHackSaved(list[index].id),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < list.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == page
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey.shade400,
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.isSaved, required this.onPressed});

  final bool isSaved;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: isSaved ? 'Remove bookmark' : 'Save hack',
      onPressed: onPressed,
      icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
    );
  }
}

class _HackCard extends StatelessWidget {
  const _HackCard({required this.hack, required this.onToggleSave});

  final LifeHack hack;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Chip(label: Text(hack.category)),
              const Spacer(),
              _SaveButton(isSaved: hack.isSaved, onPressed: onToggleSave),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hack.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              hack.tipBody,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Swipe for next hack',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
