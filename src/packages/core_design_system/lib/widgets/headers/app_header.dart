import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

/// Header variant types
enum AppHeaderVariant {
  /// Standard app header with back button
  standard,
  
  /// Transparent header for hero screens
  transparent,
  
  /// Solid colored header
  solid,
  
  /// Header with search bar
  search,
}

/// AppHeader - Main app header widget
/// 
/// Features:
/// - Back button (optional)
/// - Title display
/// - Notification icon with badge
/// - Profile avatar
/// - Search bar (optional)
/// 
/// Usage:
/// ```dart
/// AppHeader(
///   title: 'Trang chủ',
///   showBackButton: true,
///   showNotification: true,
///   notificationCount: 3,
/// )
/// ```
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  /// Header title
  final String title;
  
  /// Header variant
  final AppHeaderVariant variant;
  
  /// Whether to show back button
  final bool showBackButton;
  
  /// Whether to show notification icon
  final bool showNotification;
  
  /// Notification badge count (0 = hide badge)
  final int notificationCount;
  
  /// Whether to show profile avatar
  final bool showProfile;
  
  /// Profile image URL
  final String? profileImageUrl;
  
  /// Custom leading widget
  final Widget? leading;
  
  /// Custom actions
  final List<Widget>? actions;
  
  /// Back button callback
  final VoidCallback? onBack;
  
  /// Notification tap callback
  final VoidCallback? onNotificationTap;
  
  /// Profile tap callback
  final VoidCallback? onProfileTap;
  
  /// Search tap callback
  final VoidCallback? onSearchTap;
  
  /// Background color
  final Color? backgroundColor;
  
  /// Title text style
  final TextStyle? titleStyle;

  const AppHeader({
    super.key,
    required this.title,
    this.variant = AppHeaderVariant.standard,
    this.showBackButton = false,
    this.showNotification = false,
    this.notificationCount = 0,
    this.showProfile = false,
    this.profileImageUrl,
    this.leading,
    this.actions,
    this.onBack,
    this.onNotificationTap,
    this.onProfileTap,
    this.onSearchTap,
    this.backgroundColor,
    this.titleStyle,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: _getBackgroundColor(),
      leading: _buildLeading(),
      title: _buildTitle(),
      centerTitle: true,
      actions: _buildActions(),
      bottom: variant == AppHeaderVariant.search 
          ? _buildSearchBar() 
          : null,
    );
  }

  Widget? _buildLeading() {
    if (leading != null) return leading;
    
    if (showBackButton) {
      return IconButton(
        onPressed: onBack,
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.arrow_back,
            color: AppColors.textPrimary,
            size: 20,
          ),
        ),
      );
    }
    
    return null;
  }

  Widget _buildTitle() {
    return Text(
      title,
      style: titleStyle ?? TextStyle(
        color: variant == AppHeaderVariant.transparent 
            ? Colors.white 
            : AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter',
      ),
    );
  }

  List<Widget>? _buildActions() {
    final List<Widget> actionWidgets = [];
    
    // Search button for standard variant
    if (variant == AppHeaderVariant.standard && onSearchTap != null) {
      actionWidgets.add(
        IconButton(
          onPressed: onSearchTap,
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.search,
              color: AppColors.textPrimary,
              size: 20,
            ),
          ),
        ),
      );
    }
    
    // Notification button
    if (showNotification) {
      actionWidgets.add(
        GestureDetector(
          onTap: onNotificationTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_outlined,
                  color: AppColors.textPrimary,
                  size: 20,
                ),
              ),
              if (notificationCount > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      notificationCount > 99 ? '99+' : notificationCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    
    // Profile button
    if (showProfile) {
      actionWidgets.add(
        GestureDetector(
          onTap: onProfileTap,
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            child: profileImageUrl != null
                ? CircleAvatar(
                    radius: 16,
                    backgroundImage: NetworkImage(profileImageUrl!),
                    backgroundColor: AppColors.grey200,
                  )
                : Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                  ),
          ),
        ),
      );
    }
    
    // Add custom actions
    if (actions != null) {
      actionWidgets.addAll(actions!);
    }
    
    return actionWidgets.isEmpty ? null : actionWidgets;
  }

  PreferredSizeWidget? _buildSearchBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: GestureDetector(
          onTap: onSearchTap,
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  color: AppColors.grey400,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tìm kiếm...',
                    style: TextStyle(
                      color: AppColors.grey400,
                      fontSize: 14,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.grey100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.grey400,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    if (backgroundColor != null) return backgroundColor!;
    
    switch (variant) {
      case AppHeaderVariant.transparent:
        return Colors.transparent;
      case AppHeaderVariant.solid:
        return AppColors.primary;
      default:
        return Colors.white;
    }
  }
}

/// AppHeaderProfile - Header specifically for profile screens
/// 
/// Usage:
/// ```dart
/// AppHeaderProfile(
///   userName: 'Nguyễn Văn A',
///   userAvatar: 'https://...',
/// )
/// ```
class AppHeaderProfile extends StatelessWidget {
  /// User display name
  final String userName;
  
  /// User avatar URL
  final String? userAvatar;
  
  /// Edit profile callback
  final VoidCallback? onEditProfile;
  
  /// Settings callback
  final VoidCallback? onSettings;

  const AppHeaderProfile({
    super.key,
    required this.userName,
    this.userAvatar,
    this.onEditProfile,
    this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (onSettings != null)
                IconButton(
                  onPressed: onSettings,
                  icon: const Icon(Icons.settings_outlined),
                  color: AppColors.textPrimary,
                )
              else
                const SizedBox(width: 48),
              Text(
                'Hồ sơ',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 16),
          // Avatar
          Stack(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.grey200,
                backgroundImage: userAvatar != null 
                    ? NetworkImage(userAvatar!) 
                    : null,
                child: userAvatar == null
                    ? const Icon(
                        Icons.person,
                        size: 48,
                        color: AppColors.grey400,
                      )
                    : null,
              ),
              if (onEditProfile != null)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: onEditProfile,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Name
          Text(
            userName,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
