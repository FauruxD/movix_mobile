import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../providers/app_providers.dart';
import 'movix_search_bar.dart';

class MovixAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const MovixAppBar({super.key, required this.active, this.showSearch = true});

  final String active;
  final bool showSearch;

  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).value;
    final user = auth?.session?.user;
    final initial = (user?.email.isNotEmpty ?? false)
        ? user!.email.characters.first.toUpperCase()
        : 'U';

    return AppBar(
      toolbarHeight: 80,
      automaticallyImplyLeading: false,
      titleSpacing: 14,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => context.go('/home'),
                child: const Text(
                  'MOVIX',
                  style: TextStyle(
                    color: AppColors.yellow,
                    fontWeight: FontWeight.w900,
                    fontSize: 21,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              if (showSearch)
                Expanded(
                  child: MovixSearchBar(
                    readOnly: true,
                    onTap: () => context.go('/search'),
                  ),
                )
              else
                const Spacer(),
              const SizedBox(width: 8),
              if (auth?.isAdmin == true)
                IconButton(
                  tooltip: 'Admin',
                  onPressed: () => context.go('/admin'),
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                ),
              _ProfileMenu(
                initial: initial,
                loggedIn: auth?.isAuthenticated == true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _NavLink(
                label: 'Film',
                active: active == 'film',
                onTap: () => context.go('/home'),
              ),
              const SizedBox(width: 24),
              _NavLink(
                label: 'Genre',
                active: active == 'genre',
                onTap: () => context.go('/genre'),
              ),
              const SizedBox(width: 24),
              _NavLink(
                label: 'Favorit',
                active: active == 'favorite',
                onTap: () => context.go('/favorites'),
              ),
            ],
          ),
        ],
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: Color(0x12FFFFFF)),
      ),
    );
  }
}

class _ProfileMenu extends ConsumerWidget {
  const _ProfileMenu({required this.initial, required this.loggedIn});

  final String initial;
  final bool loggedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'Akun',
      color: AppColors.card,
      onSelected: (value) async {
        if (value == 'login') {
          context.push('/login');
          return;
        }

        if (value == 'logout') {
          await ref.read(authControllerProvider.notifier).logout();
          if (context.mounted) context.go('/home');
        }
      },
      itemBuilder: (context) => [
        if (!loggedIn)
          const PopupMenuItem(value: 'login', child: Text('Login'))
        else
          const PopupMenuItem(value: 'logout', child: Text('Logout')),
      ],
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: AppColors.amber,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Positioned(
            right: -1,
            top: -1,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: loggedIn ? Colors.greenAccent : AppColors.red,
                border: Border.all(color: AppColors.black, width: 1),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          color: active ? Colors.white : Colors.white,
          fontSize: 14,
          fontWeight: active ? FontWeight.w800 : FontWeight.w400,
        ),
      ),
    );
  }
}
