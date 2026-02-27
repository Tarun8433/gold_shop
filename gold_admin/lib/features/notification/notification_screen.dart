import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../core/network/api_constants.dart';
import '../../core/network/api_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final ApiService _apiService = Get.find<ApiService>();
  List<Map<String, dynamic>> notifications = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response =
          await _apiService.get(ApiConstants.notifications);
      final List<dynamic> items = response as List<dynamic>;
      final now = DateTime.now();
      notifications = items.map((raw) {
        final json = raw as Map<String, dynamic>;
        final createdAt = json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : now;
        final isRead = json['read'] == true;
        final duration = now.difference(createdAt);
        String timeLabel;
        if (duration.inMinutes < 60) {
          timeLabel = '${duration.inMinutes} min ago';
        } else if (duration.inHours < 24) {
          timeLabel = '${duration.inHours} hours ago';
        } else {
          timeLabel = '${duration.inDays} days ago';
        }
        String dateLabel;
        final today = DateTime(now.year, now.month, now.day);
        final createdDay =
            DateTime(createdAt.year, createdAt.month, createdAt.day);
        final diffDays =
            today.difference(createdDay).inDays;
        if (diffDays == 0) {
          dateLabel = 'Today';
        } else if (diffDays == 1) {
          dateLabel = 'Yesterday';
        } else {
          dateLabel = 'Earlier';
        }
        return {
          'id': json['_id'] ?? '',
          'title': json['title'] ?? '',
          'body': json['message'] ?? '',
          'time': timeLabel,
          'type': json['type'] ?? 'system',
          'isNew': !isRead,
          'date': dateLabel,
        };
      }).toList();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await _apiService.put(
        ApiConstants.notificationsReadAll,
        {},
      );
      setState(() {
        for (var notification in notifications) {
          notification['isNew'] = false;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text("All notifications marked as read")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _deleteNotification(String id) async {
    try {
      await _apiService.delete(
        ApiConstants.notificationById(id),
      );
      setState(() {
        notifications.removeWhere(
          (item) => item['id'] == id,
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Group notifications by date
    Map<String, List<Map<String, dynamic>>> groupedNotifications = {};
    for (var notification in notifications) {
      String date = notification['date'];
      if (!groupedNotifications.containsKey(date)) {
        groupedNotifications[date] = [];
      }
      groupedNotifications[date]!.add(notification);
    }

    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background(context),
            elevation: 0,
            floating: true,
            pinned: true,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: AppColors.text(context)),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              "Notifications",
              style: TextStyle(
                color: AppColors.text(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            actions: [
              if (notifications.isNotEmpty)
                TextButton(
                  onPressed: _markAllAsRead,
                  child: Text(
                    "Read All",
                    style: TextStyle(
                      color: AppColors.green(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
            ],
          ),
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (notifications.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.green(context).withValues(alpha: 0.05),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_none_outlined,
                        size: 48,
                        color: AppColors.green(context).withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "No Notifications",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "You're all caught up!",
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  String date = groupedNotifications.keys.elementAt(index);
                  List<Map<String, dynamic>> items = groupedNotifications[date]!;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                        child: Text(
                          date.toUpperCase(),
                          style: TextStyle(
                            fontSize: 13,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                      ...items.map((item) => _buildNotificationItem(item)),
                    ],
                  );
                },
                childCount: groupedNotifications.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> notification) {
    IconData icon;
    Color iconColor;
    
    switch (notification['type']) {
      case 'order':
        icon = Icons.local_shipping_outlined;
        iconColor = Colors.blue;
        break;
      case 'promo':
        icon = Icons.local_offer_outlined;
        iconColor = AppColors.gold(context);
        break;
      case 'system':
      default:
        icon = Icons.info_outline;
        iconColor = AppColors.green(context);
        break;
    }

    return Dismissible(
      key: Key(notification['id']),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.shade50,
        child: const Icon(Icons.delete_outline, color: Colors.red),
      ),
      onDismissed: (direction) => _deleteNotification(notification['id']),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: notification['isNew'] 
              ? AppColors.green(context).withValues(alpha: 0.03) 
              : Colors.transparent,
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.white
                    : Colors.grey.shade800,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification['title'],
                          style: TextStyle(
                            fontWeight: notification['isNew'] ? FontWeight.bold : FontWeight.w600,
                            fontSize: 15,
                            color: AppColors.text(context),
                          ),
                        ),
                      ),
                      Text(
                        notification['time'],
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notification['body'],
                    style: TextStyle(
                      color: notification['isNew'] 
                          ? AppColors.text(context).withValues(alpha: 0.8) 
                          : Colors.grey.shade600,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            if (notification['isNew'])
              Container(
                margin: const EdgeInsets.only(left: 8, top: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.gold(context),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
