import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/assets.dart';
import '../../../core/services/tts_service/tts_dervice.dart';
import '../../../core/utils/app_routes.dart';
import '../../authentication/firebase_auth_service.dart';
import '../controllers/quiz_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  static const String screenName = 'ResultScreen';
  final FirebaseAuthService _authService = FirebaseAuthService();
  bool _isSavingData = false;

  @override
  void initState() {
    super.initState();
    TtsService.to.setCurrentScreen(screenName);
  }

  // Function to save dyslexia test results to Firestore
  Future<void> _saveDyslexiaTestResults(QuizController controller) async {
    if (_isSavingData) return;

    setState(() {
      _isSavingData = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _showSnackBar('يجب تسجيل الدخول لحفظ النتائج', isError: true);
        return;
      }

      // Check if user already has a dyslexia test
      bool hasTest = await _authService.hasDyslexiaTest(user.uid);
      if (hasTest) {
        _showSnackBar('لقد قمت بإجراء الاختبار من قبل', isError: true);
        Navigator.pushReplacementNamed(context, AppRoutes.home);
        return;
      }

      // Calculate total duration
      final totalDuration = controller.results
          .fold<double>(0, (sum, result) => sum + result.duration);

      // Create dyslexia test data
      Map<String, dynamic> dyslexiaTestData = {
        'correctAnswers': controller.correctAnswers.value,
        'incorrectAnswers': controller.incorrectAnswers.value,
        'totalQuestions': controller.exercises.length,
        'riskLevel': controller.getRiskLevel(),
        'averageResponseTime': totalDuration / controller.exercises.length,
        'totalDuration': totalDuration,
        'testDate': DateTime.now().toIso8601String(),
        'detailedResults': controller.results
            .map((result) => {
                  'question': result.question,
                  'userAnswer': result.userAnswer,
                  'correctAnswer': result.correctAnswer,
                  'isCorrect': result.isCorrect,
                  'duration': result.duration,
                })
            .toList(),
      };

      // Save to Firestore in dyslexia_test subcollection
      await _authService.saveDyslexiaTestResults(user.uid, dyslexiaTestData);

      _showSnackBar('تم حفظ نتائج الاختبار بنجاح');

      // Navigate to home screen
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } catch (e) {
      _showSnackBar('حدث خطأ أثناء حفظ النتائج: $e', isError: true);
    } finally {
      setState(() {
        _isSavingData = false;
      });
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Theme.of(context).colorScheme.error
            : Theme.of(context).snackBarTheme.backgroundColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<QuizController>();

    return Container(
      decoration: const BoxDecoration(
          image: DecorationImage(
              image: AssetImage(Assets.assetsImagesBackground),
              fit: BoxFit.cover)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('نتائج الاختبار',
              style: TextStyle(color: Colors.white, fontSize: 20.sp)),
          backgroundColor: Colors.transparent,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Obx(() => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Summary card
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          children: [
                            Text(
                              'ملخص النتائج',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontSize: 20.sp),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    'عدد الإجابات الصحيحة: ${controller.correctAnswers.value} من ${controller.exercises.length}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(fontSize: 16.sp),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    TtsService.to
                                            .isSpeakingForScreen(screenName)
                                        ? Icons.stop
                                        : Icons.volume_up,
                                    size: 24.sp,
                                  ),
                                  onPressed: () {
                                    if (TtsService.to
                                        .isSpeakingForScreen(screenName)) {
                                      TtsService.to.stopSpeaking();
                                    } else {
                                      TtsService.to.speak(
                                        text:
                                            'عدد الإجابات الصحيحة: ${controller.correctAnswers.value} من ${controller.exercises.length}. الزمن الكلي: ${controller.getTotalTime()}',
                                        screenName: screenName,
                                        language: 'ar-SA',
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'الزمن الكلي: ${controller.getTotalTime()}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(fontSize: 16.sp),
                            ),
                            SizedBox(height: 16.h),
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color:
                                    controller.getRiskColor().withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                    color: controller.getRiskColor()),
                              ),
                              child: Text(
                                'مستوى الخطر: ${controller.getRiskLevel()}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontSize: 16.sp,
                                      color: controller.getRiskColor(),
                                      fontWeight: FontWeight.bold,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // FL Chart Card
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          children: [
                            Text(
                              'نسبة الإجابات الصحيحة والخاطئة',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontSize: 18.sp),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 16.h),
                            SizedBox(
                              height: 200.h,
                              child: ResultPieChart(
                                correctAnswers: controller.correctAnswers.value,
                                incorrectAnswers:
                                    controller.incorrectAnswers.value,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildLegendItem(Colors.green, 'صحيح'),
                                SizedBox(width: 24.w),
                                _buildLegendItem(Colors.red, 'خطأ'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Results table
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'تفاصيل الإجابات',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontSize: 20.sp),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 16.h),
                            _buildResultsTable(context, controller),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      width: double.infinity,
                      height: 56.h,
                      decoration: BoxDecoration(
                        gradient: _isSavingData
                            ? LinearGradient(
                                colors: [
                                  Colors.orange.shade300,
                                  Colors.orange.shade500,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : LinearGradient(
                                colors: [
                                  Colors.green.shade400,
                                  Colors.green.shade600,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                        borderRadius: BorderRadius.circular(28.r),
                        boxShadow: [
                          BoxShadow(
                            color: _isSavingData
                                ? Colors.orange.withOpacity(0.4)
                                : Colors.green.withOpacity(0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                            spreadRadius: 2,
                          ),
                          BoxShadow(
                            color: Colors.white.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, -2),
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28.r),
                          onTap: _isSavingData
                              ? null
                              : () => _saveDyslexiaTestResults(controller),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20.w, vertical: 16.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Animated Icon
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 400),
                                  transitionBuilder: (Widget child,
                                      Animation<double> animation) {
                                    return RotationTransition(
                                      turns: animation,
                                      child: ScaleTransition(
                                        scale: animation,
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: _isSavingData
                                      ? SizedBox(
                                          key: const ValueKey('loading'),
                                          width: 24.sp,
                                          height: 24.sp,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                          ),
                                        )
                                      : Container(
                                          key: const ValueKey('home'),
                                          padding: EdgeInsets.all(4.sp),
                                          decoration: BoxDecoration(
                                            color:
                                                Colors.white.withOpacity(0.2),
                                            borderRadius:
                                                BorderRadius.circular(12.r),
                                          ),
                                          child: Icon(
                                            Icons.home_rounded,
                                            size: 20.sp,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),

                                SizedBox(width: 12.w),

                                // Animated Text
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 300),
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontFamily: 'maqroo',
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                  child: Text(
                                    _isSavingData
                                        ? 'جاري الحفظ...'
                                        : 'ابدأ رحلتك معنا',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  ],
                )),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16.w,
          height: 16.w,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 8.w),
        Text(label, style: TextStyle(fontSize: 14.sp)),
      ],
    );
  }

  Widget _buildResultsTable(BuildContext context, QuizController controller) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 12.w,
        columns: [
          DataColumn(label: Text('السؤال', style: TextStyle(fontSize: 14.sp))),
          DataColumn(label: Text('إجابتك', style: TextStyle(fontSize: 14.sp))),
          DataColumn(
              label:
                  Text('الإجابة الصحيحة', style: TextStyle(fontSize: 14.sp))),
          DataColumn(label: Text('النتيجة', style: TextStyle(fontSize: 14.sp))),
          DataColumn(
              label: Text('الوقت (ثانية)', style: TextStyle(fontSize: 14.sp))),
        ],
        rows: controller.results.map((result) {
          return DataRow(
            color: WidgetStateProperty.all(
              result.isCorrect
                  ? Colors.green.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1),
            ),
            cells: [
              DataCell(SizedBox(
                width: 150.w,
                child: Text(result.question,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14.sp)),
              )),
              DataCell(
                  Text(result.userAnswer, style: TextStyle(fontSize: 14.sp))),
              DataCell(Text(result.correctAnswer,
                  style: TextStyle(fontSize: 14.sp))),
              DataCell(Text(result.status, style: TextStyle(fontSize: 14.sp))),
              DataCell(Text(result.duration.toStringAsFixed(2),
                  style: TextStyle(fontSize: 14.sp))),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class ResultPieChart extends StatelessWidget {
  final int correctAnswers;
  final int incorrectAnswers;

  const ResultPieChart({
    super.key,
    required this.correctAnswers,
    required this.incorrectAnswers,
  });

  @override
  Widget build(BuildContext context) {
    final total = correctAnswers + incorrectAnswers;
    // Ensure we don't divide by zero
    final correctPercentage = total > 0 ? correctAnswers / total * 100 : 0.0;

    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sectionsSpace: 0,
            centerSpaceRadius: 50,
            sections: [
              // Correct answers section
              PieChartSectionData(
                color: Colors.green,
                value: correctAnswers.toDouble(),
                title:
                    '', // No title in the section - we'll display it in the center
                radius: 50,
                titleStyle: const TextStyle(
                  fontSize: 0,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              // Incorrect answers section
              PieChartSectionData(
                color: Colors.red,
                value: incorrectAnswers.toDouble(),
                title:
                    '', // No title in the section - we'll display it in the center
                radius: 50,
                titleStyle: const TextStyle(
                  fontSize: 0,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        // Center text
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${correctPercentage.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'نسبة الإجابات الصحيحة',
              style: TextStyle(fontSize: 14.sp),
            ),
          ],
        ),
      ],
    );
  }
}
