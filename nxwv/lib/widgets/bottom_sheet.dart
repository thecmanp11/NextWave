import 'package:flutter/material.dart';
import 'package:nxwv/utils/constants.dart';

class NWBottomSheet extends StatelessWidget {
  static const double _defaultMaxHeightFactor = 0.8;
  const NWBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.action,
    this.maxHeightFactor = _defaultMaxHeightFactor,
  });

  final Widget child;
  final String? title;
  final Widget? action;
  final double maxHeightFactor;

  /// Helper to open the modal bottom sheet cleanly from anywhere.
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    String? title,
    Widget? action,
    // double maxHeightFactor = 0.9,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NWBottomSheet(
        title: title,
        action: action,
        maxHeightFactor: _defaultMaxHeightFactor,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * maxHeightFactor;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          decoration: BoxDecoration(
            color: kNwBkg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // TITLE
                  if (title != null) ...[
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Image.asset(
                            'assets/images/logo/wave_192.png',
                            width: 24,
                            height: 24,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Text(
                          title!,
                          style: NwTextStyles.title.c(Colors.white).bold(),
                        ),
                      ],
                    ),
                  ],

                  // ACTION
                  ?action,
                ],
              ),

              const SizedBox(height: 12),

              Flexible(
                child: SingleChildScrollView(
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
