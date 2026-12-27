import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/features/templates/domain/template_rules.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/features/accounts/presentation/accounts_view.dart';
import 'package:coinpath/features/categories/presentation/categories_view.dart';
import 'package:coinpath/features/goals/presentation/goals_view.dart';
import 'package:coinpath/features/subscriptions/presentation/subscriptions_view.dart';
import 'package:coinpath/features/loans/presentation/loans_view.dart';
import 'package:coinpath/features/bill_split/presentation/bill_splitter_view.dart';
import 'package:coinpath/features/assets/presentation/assets_view.dart';
import 'package:coinpath/features/tags/presentation/tags_view.dart';
import 'package:coinpath/features/settings/presentation/settings_view.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/features/templates/presentation/templates_view.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/home_widget/presentation/home_widgets_view.dart';

class MoreView extends ConsumerWidget {
  const MoreView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountCount = ref.watch(accountsProvider.select((l) => l.length));
    final categoryCount = ref.watch(categoriesProvider.select((l) => l.length));
    final goalCount = ref.watch(goalsProvider.select((l) => l.length));
    final subscriptionCount = ref.watch(
      subscriptionsProvider.select((l) => l.length),
    );
    final activeLoanCount = ref.watch(
      loansProvider.select((l) => l.where((x) => !x.isSettled).length),
    );
    final billSplitCount = ref.watch(
      billSplitsProvider.select((l) => l.length),
    );
    final assetCount = ref.watch(assetsProvider.select((l) => l.length));
    final tagCount = ref.watch(labelStatsProvider.select((l) => l.tags.length));
    final peopleCount = ref.watch(
      labelStatsProvider.select((l) => l.people.length),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('More Features')),
      body: ListView(
        padding: context.scrollPadding(),
        children: [
          _buildHubCard(
            context,
            items: [
              _HubItem(
                icon: Icons.account_balance,
                color: Theme.of(context).colorScheme.primary,
                title: 'Accounts',
                subtitle: '$accountCount bank, cash & cards',
                onTap: () => context.pushPage<void>(const AccountsView()),
              ),
              _HubItem(
                icon: Icons.category,
                color: AppColors.secondary,
                title: 'Categories',
                subtitle: '$categoryCount custom categories',
                onTap: () => context.pushPage<void>(const CategoriesView()),
              ),
              _HubItem(
                icon: Icons.flag,
                color: Colors.amber[800]!,
                title: 'Savings Goals',
                subtitle: '$goalCount target milestones',
                onTap: () => context.pushPage<void>(const GoalsView()),
              ),
              _HubItem(
                icon: Icons.repeat,
                color: isDark ? Colors.indigo.shade300 : Colors.indigo,
                title: 'Subscriptions & Bills',
                subtitle: '$subscriptionCount recurring services',
                onTap: () => context.pushPage<void>(const SubscriptionsView()),
              ),
              _HubItem(
                icon: Icons.flash_on,
                color: Colors.orange[900]!,
                title: 'Templates',
                subtitle: _templateSubtitle(ref),
                onTap: () => context.pushPage<void>(const TemplatesView()),
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildHubCard(
            context,
            items: [
              _HubItem(
                icon: Icons.handshake,
                color: isDark ? Colors.teal.shade300 : Colors.teal[700]!,
                title: 'Loans & Debts',
                subtitle: '$activeLoanCount active balances',
                onTap: () => context.pushPage<void>(const LoansView()),
              ),
              _HubItem(
                icon: Icons.pie_chart,
                color: Colors.deepOrange,
                title: 'Bill Splitter',
                subtitle: '$billSplitCount group expenses',
                onTap: () => context.pushPage<void>(const BillSplitterView()),
              ),
              _HubItem(
                icon: Icons.trending_up,
                color: Colors.green[700]!,
                title: 'Assets & Net Worth',
                subtitle: '$assetCount portfolio assets',
                onTap: () => context.pushPage<void>(const AssetsView()),
              ),
              _HubItem(
                icon: Icons.label,
                color: Colors.blueGrey,
                title: 'Labels, People & Places',
                subtitle: '$tagCount tags • $peopleCount people',
                onTap: () => context.pushPage<void>(const TagsView()),
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildHubCard(
            context,
            items: [
              if (homeWidgetsAvailable)
                _HubItem(
                  icon: Icons.widgets_outlined,
                  color: Theme.of(context).colorScheme.primary,
                  title: 'Home Screen Widgets',
                  onTap: () => context.pushPage<void>(const HomeWidgetsView()),
                ),
              _HubItem(
                icon: Icons.settings,
                color: isDark ? Colors.grey.shade400 : Colors.grey[700]!,
                title: 'Settings',
                onTap: () => context.pushPage<void>(const SettingsView()),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _templateSubtitle(WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final templates = ref.watch(templatesProvider);
    final total = templates.length;
    if (total == 0) return 'Log repeat items in one tap';
    final broken = templates
        .where(
          (t) => templateIssues(
            t,
            accounts: accounts,
            categories: categories,
          ).isNotEmpty,
        )
        .length;
    return broken == 0
        ? '$total quick-add shortcuts'
        : '$total shortcuts • $broken need attention';
  }

  Widget _buildHubCard(BuildContext context, {required List<_HubItem> items}) {
    final theme = Theme.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: item.color.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon, color: item.color, size: 22),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                subtitle: item.subtitle == null
                    ? null
                    : Text(
                        item.subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: item.onTap,
              ),
              if (index < items.length - 1)
                const Divider(height: 1, indent: 64),
            ],
          );
        }),
      ),
    );
  }
}

class _HubItem {
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _HubItem({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    required this.onTap,
  });
}
