import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/models/user_model.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final isClient = user?.role == UserRole.client;

    return AppScaffold(
      currentRoute: '/notifications',
      navItems: isClient
          ? const [
              BottomNavItem(
                icon: Icons.cleaning_services,
                label: 'My Jobs',
                route: '/client/home',
              ),
              BottomNavItem(
                icon: Icons.add_circle,
                label: 'Post Job',
                route: '/client/post-job',
              ),
              BottomNavItem(
                icon: Icons.person,
                label: 'Profile',
                route: '/client/profile',
              ),
            ]
          : const [
              BottomNavItem(
                icon: Icons.work,
                label: 'My Jobs',
                route: '/cleaner/home',
              ),
              BottomNavItem(
                icon: Icons.search,
                label: 'Find Jobs',
                route: '/cleaner/available-jobs',
              ),
              BottomNavItem(
                icon: Icons.person,
                label: 'Profile',
                route: '/cleaner/profile',
              ),
            ],
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (isClient) {
              context.go('/client/home');
            } else {
              context.go('/cleaner/home');
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark all as read',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All notifications marked as read')),
              );
            },
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _NotificationCard(
            icon: Icons.check_circle,
            iconColor: Colors.green,
            title: 'Job Accepted',
            message: 'A cleaner has accepted your job at 123 High Street',
            time: '2 hours ago',
            isUnread: true,
            onTap: () {
              // Navigate to job details
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Navigate to job details')),
              );
            },
          ),
          _NotificationCard(
            icon: Icons.verified,
            iconColor: const Color(0xFF14B8A6),
            title: 'Client Approved',
            message: 'Client approved you for the job. You can now start cleaning!',
            time: '5 hours ago',
            isUnread: true,
            onTap: () {},
          ),
          _NotificationCard(
            icon: Icons.message,
            iconColor: Colors.blue,
            title: 'New Message',
            message: 'You have a new message about your job',
            time: '1 day ago',
            isUnread: false,
            onTap: () {},
          ),
          _NotificationCard(
            icon: Icons.star,
            iconColor: Colors.amber,
            title: 'New Review',
            message: 'You received a 5-star review from a client',
            time: '2 days ago',
            isUnread: false,
            onTap: () {},
          ),
          _NotificationCard(
            icon: Icons.payment,
            iconColor: Colors.green,
            title: 'Payment Received',
            message: '£45.00 has been added to your account',
            time: '3 days ago',
            isUnread: false,
            onTap: () {},
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'You\'re all caught up! 🎉',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String time;
  final bool isUnread;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.time,
    required this.isUnread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isUnread ? const Color(0xFF14B8A6).withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnread
              ? const Color(0xFF14B8A6).withOpacity(0.3)
              : Colors.grey.shade200,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          if (isUnread)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF14B8A6),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        message,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade700,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            time,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade500,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
