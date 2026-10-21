import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:duber_client/core/theme/duber_shadows.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Accessible slide-to-confirm control adhering to the Duber design system.
///
/// Used for critical safety and availability transitions: "Go Online", "Go Offline",
/// "SLIDE TO START TRIP", and "SLIDE TO COMPLETE TRIP".
class DuberSlideAction extends StatefulWidget {
  const DuberSlideAction({
    super.key,
    required this.label,
    required this.onSlideComplete,
    this.sliderColor = AppColors.limeGreen,
    this.thumbColor = AppColors.ink,
    this.textColor = AppColors.ink,
    this.height = 56.0,
    this.semanticLabel,
    this.thumbIcon = Icons.chevron_right_rounded,
    this.resetOnComplete = true,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onSlideComplete;
  final Color sliderColor;
  final Color thumbColor;
  final Color textColor;
  final double height;
  final String? semanticLabel;
  final IconData thumbIcon;
  final bool resetOnComplete;
  final bool enabled;

  @override
  State<DuberSlideAction> createState() => _DuberSlideActionState();
}

bool get _isRunningInTest =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');

class _DuberSlideActionState extends State<DuberSlideAction>
    with SingleTickerProviderStateMixin {
  double _dragPosition = 0.0;
  bool _isCompleted = false;
  late AnimationController _animController;
  late Animation<double> _pulseAnimation;
  Animation<double>? _snapAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _pulseAnimation = Tween<double>(begin: 0.0, end: 5.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    if (!_isRunningInTest) {
      _animController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant DuberSlideAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.label != widget.label ||
        oldWidget.sliderColor != widget.sliderColor ||
        oldWidget.enabled != widget.enabled) {
      setState(() {
        _dragPosition = 0.0;
        _isCompleted = false;
      });
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _completeAction() {
    if (_isCompleted || !widget.enabled) return;
    setState(() {
      _isCompleted = true;
    });
    HapticFeedback.heavyImpact();
    widget.onSlideComplete();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details, double maxDrag) {
    if (_isCompleted) return;
    setState(() {
      _dragPosition = (_dragPosition + details.delta.dx).clamp(0.0, maxDrag);
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details, double maxDrag) {
    if (_isCompleted) return;
    if (_dragPosition >= maxDrag * 0.70) {
      setState(() {
        _dragPosition = maxDrag;
      });
      _completeAction();
    } else {
      // Smooth animated snap back
      final startPos = _dragPosition;
      final controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 220),
      );
      _snapAnimation = Tween<double>(begin: startPos, end: 0.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeOutCubic),
      )..addListener(() {
          setState(() {
            _dragPosition = _snapAnimation!.value;
          });
        });
      controller.forward().then((_) => controller.dispose());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.semanticLabel ?? widget.label,
      onTap: widget.enabled ? _completeAction : null,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final thumbSize = widget.height - 8;
          final maxDrag = width - thumbSize - 8;

          return Container(
            decoration: BoxDecoration(
              borderRadius: DuberRadii.borderPill,
              boxShadow: DuberShadows.elevation2,
            ),
            child: Material(
              color: widget.sliderColor,
              borderRadius: DuberRadii.borderPill,
              child: InkWell(
                onTap: widget.enabled ? _completeAction : null,
                borderRadius: DuberRadii.borderPill,
                child: SizedBox(
                  width: width,
                  height: widget.height,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Track Label with animated arrow pulse
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                widget.label,
                                style: AppTextStyles.button.copyWith(
                                  color: widget.textColor,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Transform.translate(
                                offset: Offset(_pulseAnimation.value, 0),
                                child: Icon(
                                  Icons.keyboard_double_arrow_right_rounded,
                                  color: widget.textColor,
                                  size: 20,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      // Draggable Thumb with micro shadow
                      Positioned(
                        left: 4 + _dragPosition,
                        child: GestureDetector(
                          onHorizontalDragUpdate: widget.enabled
                              ? (details) => _onHorizontalDragUpdate(
                                    details,
                                    maxDrag,
                                  )
                              : null,
                          onHorizontalDragEnd: widget.enabled
                              ? (details) => _onHorizontalDragEnd(
                                    details,
                                    maxDrag,
                                  )
                              : null,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: thumbSize,
                            height: thumbSize,
                            decoration: BoxDecoration(
                              color: widget.thumbColor,
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x26000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                widget.thumbIcon,
                                color: widget.sliderColor,
                                size: 26,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
