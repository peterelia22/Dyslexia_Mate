import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import '../../../core/widgets/custom_snackBar.dart';

class AuditoryMemoryInput extends StatefulWidget {
  final TextEditingController controller;
  final bool isEnabled;
  final VoidCallback onSubmitted;
  final BuildContext parentContext;

  const AuditoryMemoryInput({
    super.key,
    required this.controller,
    required this.isEnabled,
    required this.onSubmitted,
    required this.parentContext,
  });

  @override
  State<AuditoryMemoryInput> createState() => _AuditoryMemoryInputState();
}

class _AuditoryMemoryInputState extends State<AuditoryMemoryInput>
    with TickerProviderStateMixin {
  late AnimationController _buttonAnimationController;
  late AnimationController _fieldAnimationController;
  late Animation<double> _buttonScaleAnimation;
  late Animation<double> _fieldScaleAnimation;
  bool _isButtonHovered = false;
  bool _isFieldFocused = false;

  @override
  void initState() {
    super.initState();
    _buttonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fieldAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _buttonScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _buttonAnimationController,
      curve: Curves.easeInOut,
    ));

    _fieldScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _fieldAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _buttonAnimationController.dispose();
    _fieldAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Beautiful Input Field
        AnimatedBuilder(
          animation: _fieldScaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _fieldScaleAnimation.value,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: _isFieldFocused
                          ? Colors.blue.withOpacity(0.3)
                          : Colors.grey.withOpacity(0.2),
                      blurRadius: _isFieldFocused ? 15 : 8,
                      offset: const Offset(0, 4),
                      spreadRadius: _isFieldFocused ? 2 : 0,
                    ),
                  ],
                ),
                child: TextField(
                  controller: widget.controller,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                  enabled: widget.isEnabled,
                  onTap: () {
                    setState(() {
                      _isFieldFocused = true;
                    });
                    _fieldAnimationController.forward();
                  },
                  onTapOutside: (event) {
                    setState(() {
                      _isFieldFocused = false;
                    });
                    _fieldAnimationController.reverse();
                    FocusScope.of(context).unfocus();
                  },
                  decoration: InputDecoration(
                    hintText: 'اكتب إجابتك هنا ',
                    hintStyle: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.r),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.r),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.r),
                      borderSide: BorderSide(
                        color: Colors.blue.shade400,
                        width: 2.5,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.r),
                      borderSide: BorderSide(
                        color: Colors.grey.shade200,
                        width: 1,
                      ),
                    ),
                    filled: true,
                    fillColor:
                        widget.isEnabled ? Colors.white : Colors.grey.shade50,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 18.h,
                    ),
                    prefixIcon: Icon(
                      Icons.edit_rounded,
                      color: _isFieldFocused
                          ? Colors.blue.shade400
                          : Colors.grey.shade400,
                      size: 24.sp,
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        SizedBox(height: 24.h),

        // Beautiful Submit Button
        AnimatedBuilder(
          animation: _buttonScaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _buttonScaleAnimation.value,
              child: GestureDetector(
                onTapDown: (_) {
                  if (widget.isEnabled) {
                    _buttonAnimationController.forward();
                  }
                },
                onTapUp: (_) {
                  if (widget.isEnabled) {
                    _buttonAnimationController.reverse();
                  }
                },
                onTapCancel: () {
                  if (widget.isEnabled) {
                    _buttonAnimationController.reverse();
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: 56.h,
                  decoration: BoxDecoration(
                    gradient: widget.isEnabled
                        ? LinearGradient(
                            colors: [
                              Colors.blue.shade400,
                              Colors.blue.shade600,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : LinearGradient(
                            colors: [
                              Colors.grey.shade300,
                              Colors.grey.shade400,
                            ],
                          ),
                    borderRadius: BorderRadius.circular(28.r),
                    boxShadow: widget.isEnabled
                        ? [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.4),
                              blurRadius: 15,
                              offset: const Offset(0, 6),
                              spreadRadius: 1,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28.r),
                      onTap: widget.isEnabled
                          ? () {
                              if (widget.controller.text.trim().isNotEmpty) {
                                widget.onSubmitted();
                              } else {
                                CustomSnackbar.show(
                                  widget.parentContext,
                                  title: 'تنبيه',
                                  message: 'يرجى إدخال إجابة قبل المتابعة',
                                  contentType: ContentType.warning,
                                );
                              }
                            }
                          : null,
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              color: Colors.white,
                              size: 24.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'تأكيد الإجابة',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
