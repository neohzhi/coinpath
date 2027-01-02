import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/features/transactions/presentation/transactions_view.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/l10n/locale_config.dart';

class TagsView extends ConsumerStatefulWidget {
  const TagsView({super.key});

  @override
  ConsumerState<TagsView> createState() => _TagsViewState();
}

class _TagsViewState extends ConsumerState<TagsView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = ref.watch(labelStatsProvider);

    final tags = labels.tags.keys.toList();
    final people = labels.people.keys.toList();
    final places = labels.places.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tagsTitle),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.tagsTabLabels(tags.length)),
            Tab(text: l10n.tagsTabPeople(people.length)),
            Tab(text: l10n.tagsTabPlaces(places.length)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildItemGrid(
            items: tags,
            icon: Icons.label_outline,
            prefix: '#',
            color: Theme.of(context).colorScheme.primary,
            counts: labels.tags,
            onTap: (item) => _open(TransactionsView(initialTag: item)),
          ),
          _buildItemGrid(
            items: people,
            icon: Icons.person_outline,
            prefix: '@',
            color: AppColors.secondary,
            counts: labels.people,
            onTap: (item) => _open(TransactionsView(initialPerson: item)),
          ),
          _buildItemGrid(
            items: places,
            icon: Icons.place_outlined,
            prefix: '',
            color: context.warningColor,
            counts: labels.places,
            onTap: (item) => _open(TransactionsView(initialPlace: item)),
          ),
        ],
      ),
    );
  }

  Widget _buildItemGrid({
    required List<String> items,
    required IconData icon,
    required String prefix,
    required Color color,
    required Map<String, int> counts,
    required void Function(String) onTap,
  }) {
    final theme = Theme.of(context);

    if (items.isEmpty) {
      return Padding(
        padding: context.scrollPadding(),
        child: EmptyState(
          icon: icon,
          title: context.l10n.tagsTitle,
          subtitle: context.l10n.tagsEmpty,
        ),
      );
    }

    return ListView.separated(
      padding: context.scrollPadding(),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = items[index];
        final count = counts[item] ?? 0;

        return AppCard(
          onTap: () => onTap(item),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          radius: 16,
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withAlpha(35),
                child: Icon(
                  icon,
                  color: AppColors.iconOnTint(
                    color,
                    isDark: theme.brightness == Brightness.dark,
                  ),
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  '$prefix$item',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  context.l10n.countTransactions(count),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _open(Widget page) => context.pushPage<void>(page);
}
