import 'package:flutter/material.dart';

/// Widget extensions for easier styling and composition
extension WidgetExtensions on Widget {
  // ==================== Padding ====================

  /// Add padding to all sides
  Widget padding(double value) {
    return Padding(
      padding: EdgeInsets.all(value),
      child: this,
    );
  }

  /// Add symmetric padding
  Widget paddingSymmetric({double horizontal = 0.0, double vertical = 0.0}) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontal,
        vertical: vertical,
      ),
      child: this,
    );
  }

  /// Add padding only
  Widget paddingOnly({
    double left = 0.0,
    double top = 0.0,
    double right = 0.0,
    double bottom = 0.0,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        left: left,
        top: top,
        right: right,
        bottom: bottom,
      ),
      child: this,
    );
  }

  /// Add padding from EdgeInsets
  Widget paddingAll(EdgeInsets padding) {
    return Padding(padding: padding, child: this);
  }

  // ==================== Margin (Container wrapper) ====================

  /// Add margin to all sides
  Widget margin(double value) {
    return Container(
      margin: EdgeInsets.all(value),
      child: this,
    );
  }

  /// Add symmetric margin
  Widget marginSymmetric({double horizontal = 0.0, double vertical = 0.0}) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: horizontal,
        vertical: vertical,
      ),
      child: this,
    );
  }

  /// Add margin only
  Widget marginOnly({
    double left = 0.0,
    double top = 0.0,
    double right = 0.0,
    double bottom = 0.0,
  }) {
    return Container(
      margin: EdgeInsets.only(
        left: left,
        top: top,
        right: right,
        bottom: bottom,
      ),
      child: this,
    );
  }

  // ==================== Alignment ====================

  /// Align widget to center
  Widget get center => Center(child: this);

  /// Align widget
  Widget align(Alignment alignment) {
    return Align(alignment: alignment, child: this);
  }

  /// Align to top left
  Widget get alignTopLeft => align(Alignment.topLeft);

  /// Align to top center
  Widget get alignTopCenter => align(Alignment.topCenter);

  /// Align to top right
  Widget get alignTopRight => align(Alignment.topRight);

  /// Align to center left
  Widget get alignCenterLeft => align(Alignment.centerLeft);

  /// Align to center right
  Widget get alignCenterRight => align(Alignment.centerRight);

  /// Align to bottom left
  Widget get alignBottomLeft => align(Alignment.bottomLeft);

  /// Align to bottom center
  Widget get alignBottomCenter => align(Alignment.bottomCenter);

  /// Align to bottom right
  Widget get alignBottomRight => align(Alignment.bottomRight);

  // ==================== Sizing ====================

  /// Set fixed width and height
  Widget size({double? width, double? height}) {
    return SizedBox(width: width, height: height, child: this);
  }

  /// Set fixed width
  Widget width(double width) {
    return SizedBox(width: width, child: this);
  }

  /// Set fixed height
  Widget height(double height) {
    return SizedBox(height: height, child: this);
  }

  /// Set square size
  Widget square(double size) {
    return SizedBox(width: size, height: size, child: this);
  }

  /// Expand to fill available space
  Widget get expanded => Expanded(child: this);

  /// Expand with flex
  Widget expand([int flex = 1]) {
    return Expanded(flex: flex, child: this);
  }

  /// Flexible widget
  Widget flexible([int flex = 1, FlexFit fit = FlexFit.loose]) {
    return Flexible(flex: flex, fit: fit, child: this);
  }

  /// Constrain with BoxConstraints
  Widget constrained({
    double? minWidth,
    double? maxWidth,
    double? minHeight,
    double? maxHeight,
  }) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth ?? 0.0,
        maxWidth: maxWidth ?? double.infinity,
        minHeight: minHeight ?? 0.0,
        maxHeight: maxHeight ?? double.infinity,
      ),
      child: this,
    );
  }

  /// Aspect ratio
  Widget aspectRatio(double ratio) {
    return AspectRatio(aspectRatio: ratio, child: this);
  }

  /// Fitted box
  Widget fitted({BoxFit fit = BoxFit.contain}) {
    return FittedBox(fit: fit, child: this);
  }

  // ==================== Decoration ====================

  /// Add background color
  Widget backgroundColor(Color color) {
    return Container(color: color, child: this);
  }

  /// Add decoration
  Widget decorated({
    Color? color,
    Border? border,
    BorderRadius? borderRadius,
    BoxShadow? boxShadow,
    Gradient? gradient,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        border: border,
        borderRadius: borderRadius,
        boxShadow: boxShadow != null ? [boxShadow] : null,
        gradient: gradient,
      ),
      child: this,
    );
  }

  /// Add rounded corners
  Widget rounded(double radius) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: this,
    );
  }

  /// Add circular clip
  Widget get circular => ClipOval(child: this);

  /// Add border
  Widget border({
    Color color = const Color(0xFF000000),
    double width = 1.0,
    BorderRadius? borderRadius,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: color, width: width),
        borderRadius: borderRadius,
      ),
      child: this,
    );
  }

  /// Add shadow
  Widget shadow({
    Color color = const Color(0x33000000),
    double blurRadius = 10.0,
    Offset offset = Offset.zero,
  }) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: blurRadius,
            offset: offset,
          ),
        ],
      ),
      child: this,
    );
  }

  // ==================== Gestures ====================

  /// Add tap gesture
  Widget onTap(VoidCallback onTap, {bool opaque = true}) {
    return GestureDetector(
      onTap: onTap,
      behavior: opaque ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
      child: this,
    );
  }

  /// Add long press gesture
  Widget onLongPress(VoidCallback onLongPress) {
    return GestureDetector(onLongPress: onLongPress, child: this);
  }

  /// Add double tap gesture
  Widget onDoubleTap(VoidCallback onDoubleTap) {
    return GestureDetector(onDoubleTap: onDoubleTap, child: this);
  }

  /// Make widget tappable with InkWell
  Widget inkWell({
    required VoidCallback onTap,
    Color? splashColor,
    Color? highlightColor,
    BorderRadius? borderRadius,
  }) {
    return InkWell(
      onTap: onTap,
      splashColor: splashColor,
      highlightColor: highlightColor,
      borderRadius: borderRadius,
      child: this,
    );
  }

  // ==================== Visibility ====================

  /// Conditionally show widget
  Widget visible(bool isVisible, {Widget? placeholder}) {
    return Visibility(
      visible: isVisible,
      replacement: placeholder ?? const SizedBox.shrink(),
      child: this,
    );
  }

  /// Show widget based on condition, otherwise show SizedBox
  Widget showIf(bool condition) {
    return condition ? this : const SizedBox.shrink();
  }

  /// Make widget opaque
  Widget opacity(double opacity) {
    return Opacity(opacity: opacity, child: this);
  }

  // ==================== Scrolling ====================

  /// Make widget scrollable (SingleChildScrollView)
  Widget scrollable({
    Axis scrollDirection = Axis.vertical,
    bool reverse = false,
    EdgeInsets? padding,
  }) {
    return SingleChildScrollView(
      scrollDirection: scrollDirection,
      reverse: reverse,
      padding: padding,
      child: this,
    );
  }

  // ==================== Positioning ====================

  /// Position widget with Positioned
  Widget positioned({
    double? left,
    double? top,
    double? right,
    double? bottom,
    double? width,
    double? height,
  }) {
    return Positioned(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      width: width,
      height: height,
      child: this,
    );
  }

  /// Position widget to fill parent
  Widget get positionedFill => Positioned.fill(child: this);

  // ==================== Transform ====================

  /// Rotate widget
  Widget rotate(double angle) {
    return Transform.rotate(angle: angle, child: this);
  }

  /// Scale widget
  Widget scale(double scale) {
    return Transform.scale(scale: scale, child: this);
  }

  /// Translate widget
  Widget translate({double x = 0.0, double y = 0.0}) {
    return Transform.translate(offset: Offset(x, y), child: this);
  }

  // ==================== Hero ====================

  /// Wrap with Hero widget
  Widget hero(String tag) {
    return Hero(tag: tag, child: this);
  }

  // ==================== SafeArea ====================

  /// Wrap with SafeArea
  Widget safeArea({
    bool top = true,
    bool bottom = true,
    bool left = true,
    bool right = true,
  }) {
    return SafeArea(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: this,
    );
  }

  // ==================== Card ====================

  /// Wrap in Card widget
  Widget card({
    Color? color,
    double? elevation,
    ShapeBorder? shape,
    EdgeInsets? margin,
  }) {
    return Card(
      color: color,
      elevation: elevation,
      shape: shape,
      margin: margin,
      child: this,
    );
  }
}
