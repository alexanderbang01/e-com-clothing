import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../providers/nav_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider);
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        children: [
          _Header(label: 'Appearance'),
          SwitchListTile(
            value: isDark,
            onChanged: (v) => ref.read(themeProvider.notifier).state = v,
            title: Text('Dark mode', style: textTheme.bodyMedium),
            subtitle: Text('Switch between light and dark appearance', style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          ),
          _Header(label: 'Notifications'),
          _Toggle(title: 'Order updates', subtitle: 'Shipping and delivery notifications', initial: true),
          _Toggle(title: 'New arrivals', subtitle: 'Be first to know about new drops', initial: false),
          _Toggle(title: 'Price drops', subtitle: 'Wishlist item price reductions', initial: true),
          _Toggle(title: 'Promotions', subtitle: 'Sales, offers and recommendations', initial: false),
          _Header(label: 'Shopping'),
          _SelectTile(
            title: 'Currency',
            value: 'USD — US Dollar',
            onTap: () {},
          ),
          _SelectTile(
            title: 'Language',
            value: 'English',
            onTap: () {},
          ),
          _SelectTile(
            title: 'Region',
            value: 'United States',
            onTap: () {},
          ),
          _Header(label: 'Privacy'),
          _Toggle(title: 'Analytics', subtitle: 'Help improve the app by sharing usage data', initial: true),
          _Toggle(title: 'Personalisation', subtitle: 'Show recommendations based on activity', initial: true),
          _Header(label: 'About'),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
            title: Text('Version', style: textTheme.bodyMedium),
            trailing: Text('1.0.0', style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
            title: Text('Terms of Service', style: textTheme.bodyMedium),
            trailing: Icon(Icons.open_in_new_rounded, size: 16, color: colors.onSurfaceVariant),
            onTap: () {},
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
            title: Text('Privacy Policy', style: textTheme.bodyMedium),
            trailing: Icon(Icons.open_in_new_rounded, size: 16, color: colors.onSurfaceVariant),
            onTap: () {},
          ),
          const SizedBox(height: AppSpacing.xxl),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.error,
                side: BorderSide(color: colors.error.withValues(alpha: 0.4)),
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Delete Account'),
            ),
          ),
          const SizedBox(height: AppSpacing.massive),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String label;

  const _Header({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.xl,
        AppSpacing.pagePadding,
        AppSpacing.xs,
      ),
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

class _Toggle extends StatefulWidget {
  final String title, subtitle;
  final bool initial;

  const _Toggle({required this.title, required this.subtitle, required this.initial});

  @override
  State<_Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<_Toggle> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: _value,
      onChanged: (v) => setState(() => _value = v),
      title: Text(widget.title, style: context.textTheme.bodyMedium),
      subtitle: Text(
        widget.subtitle,
        style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
    );
  }
}

class _SelectTile extends StatelessWidget {
  final String title, value;
  final VoidCallback onTap;

  const _SelectTile({required this.title, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      title: Text(title, style: context.textTheme.bodyMedium),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
          const SizedBox(width: 4),
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.colors.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
    );
  }
}
