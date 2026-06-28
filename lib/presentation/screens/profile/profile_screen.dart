import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/order.dart';
import '../../providers/nav_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/wishlist_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(orderProvider);
    final wishlistCount = ref.watch(wishlistProvider).length;
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.settings_outlined, color: colors.onSurface),
            onPressed: () => context.push('/profile/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          // Avatar + name
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    'AE',
                    style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.base),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Alex Eriksen', style: textTheme.headlineSmall),
                  const SizedBox(height: 2),
                  Text('alex@example.com', style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                ],
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Edit', style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          // Stats row
          Row(
            children: [
              _Stat(value: '${orders.length}', label: 'Orders'),
              _StatDivider(),
              _Stat(value: '$wishlistCount', label: 'Saved'),
              _StatDivider(),
              const _Stat(value: '1,240', label: 'Points'),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          // Recent orders
          if (orders.isNotEmpty) ...[
            _SectionLabel(label: 'Recent orders'),
            const SizedBox(height: AppSpacing.sm),
            ...orders.take(2).map((o) => _OrderRow(
                  orderId: o.id,
                  status: o.status.label,
                  itemCount: o.itemCount,
                  total: o.total,
                  onTap: () => context.push('/profile/orders'),
                )),
            TextButton(
              onPressed: () => context.push('/profile/orders'),
              child: Text('View all orders', style: textTheme.bodySmall),
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),
          ],
          _SectionLabel(label: 'Account'),
          _SettingsTile(
            icon: Icons.location_on_outlined,
            label: 'Saved addresses',
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.credit_card_outlined,
            label: 'Payment methods',
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.notifications_outlined,
            label: 'Notifications',
            onTap: () {},
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          _SectionLabel(label: 'Preferences'),
          _SettingsTile(
            icon: Icons.brightness_6_outlined,
            label: 'Dark mode',
            trailing: Switch(
              value: ref.watch(themeProvider),
              onChanged: (v) => ref.read(themeProvider.notifier).state = v,
            ),
          ),
          _SettingsTile(
            icon: Icons.language_outlined,
            label: 'Language',
            value: 'English',
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.attach_money_rounded,
            label: 'Currency',
            value: 'USD',
            onTap: () {},
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          _SectionLabel(label: 'Support'),
          _SettingsTile(
            icon: Icons.help_outline_rounded,
            label: 'Help center',
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            label: 'Privacy policy',
            onTap: () {},
          ),
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.error,
              side: BorderSide(color: colors.error.withValues(alpha: 0.4)),
              minimumSize: const Size(double.infinity, 48),
            ),
            child: const Text('Sign Out'),
          ),
          const SizedBox(height: AppSpacing.massive),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;

  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: context.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      color: context.colors.outlineVariant,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        label.toUpperCase(),
        style: context.textTheme.labelSmall?.copyWith(
          color: context.colors.onSurfaceVariant,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final String orderId, status;
  final int itemCount;
  final double total;
  final VoidCallback onTap;

  const _OrderRow({
    required this.orderId,
    required this.status,
    required this.itemCount,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(orderId, style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
      subtitle: Text(
        '$itemCount item${itemCount != 1 ? 's' : ''} · ${total.toStringAsFixed(2)}',
        style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: context.colors.primaryContainer,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(status, style: context.textTheme.labelSmall),
      ),
      onTap: onTap,
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 20, color: context.colors.onSurfaceVariant),
      title: Text(label, style: context.textTheme.bodyMedium),
      trailing: trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null)
                Text(value!, style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
              const SizedBox(width: 4),
              if (onTap != null)
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.colors.onSurfaceVariant),
            ],
          ),
      onTap: onTap,
    );
  }
}
