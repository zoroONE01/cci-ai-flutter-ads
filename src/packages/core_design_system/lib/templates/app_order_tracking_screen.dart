// ─────────────────────────────────────────────────────────────────
// app_order_tracking_screen.dart — Screen-Level Template Widget
// Order tracking screen with navigation and state management
// Design tokens: primary=#F21E78, surface=#F5F7FD
// ─────────────────────────────────────────────────────────────────

library app_order_tracking_screen;

import 'package:flutter/material.dart';
import '../constants/constants.dart';
import 'app_order_tracking_page.dart';

/// AppOrderTrackingScreen - Screen-level template widget
/// Wraps AppOrderTrackingPage with scaffold, app bar, and screen-level concerns
/// 
/// Usage:
/// ```dart
/// AppOrderTrackingScreen(
///   tabs: [...],
///   onTabSelected: (index) {},
///   getOrdersForTab: (status) => [...],
///   onOrderTap: (order) {},
/// )
/// ```
class AppOrderTrackingScreen extends StatefulWidget {
  const AppOrderTrackingScreen({
    super.key,
    required this.tabs,
    required this.getOrdersForTab,
    required this.onOrderTap,
    this.title = 'Theo dõi đơn hàng',
    this.onBack,
  });

  /// Tab items
  final List<AppOrderTrackingTab> tabs;

  /// Callback to get orders for a specific status
  final List<AppOrderTrackingItem> Function(OrderStatus status) getOrdersForTab;

  /// Callback when order is tapped
  final void Function(AppOrderTrackingItem order) onOrderTap;

  /// Screen title
  final String title;

  /// Back button callback (optional)
  final VoidCallback? onBack;

  @override
  State<AppOrderTrackingScreen> createState() => _AppOrderTrackingScreenState();
}

class _AppOrderTrackingScreenState extends State<AppOrderTrackingScreen> {
  int _selectedTab = 0;
  bool _isLoading = false;
  String? _errorMessage;
  late List<AppOrderTrackingItem> _orders;

  @override
  void initState() {
    super.initState();
    _orders = widget.getOrdersForTab(widget.tabs[_selectedTab].status);
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedTab = index;
      _orders = widget.getOrdersForTab(widget.tabs[index].status);
    });
  }

  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Simulate refresh delay
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        setState(() {
          _orders = widget.getOrdersForTab(widget.tabs[_selectedTab].status);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSubtle,
      appBar: _buildAppBar(),
      body: AppOrderTrackingPage(
        tabs: widget.tabs,
        selectedTab: _selectedTab,
        onTabSelected: _onTabSelected,
        orders: _orders,
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRefresh: _onRefresh,
        onOrderTap: widget.onOrderTap,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios,
          color: AppColors.textPrimary,
          size: AppSpacing.iconSm,
        ),
        onPressed: widget.onBack ?? () => Navigator.of(context).pop(),
      ),
      title: Text(
        widget.title,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: AppTypography.fontSize18,
          fontWeight: AppTypography.semiBold,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          color: AppColors.grey200,
          height: 1,
        ),
      ),
    );
  }
}
