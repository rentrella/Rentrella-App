import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';
import 'package:rentrella/core/widgets/sheet/sheet_frame.dart';

/// 아래에서 올라오는 긴 글 입력 시트 (문의하기)
///
/// 제목, 안내 문구, 라벨 + 140 높이 입력칸 + 글자 수, 하단 버튼 하나로 구성한다.
/// 입력값과 제출 상태는 호출하는 쪽(Bloc)이 들고 있다.
class TextInputSheet extends StatelessWidget {
  const TextInputSheet({
    super.key,
    required this.title,
    required this.description,
    required this.label,
    required this.hint,
    required this.maxLength,
    required this.length,
    required this.onChanged,
    required this.submitLabel,
    required this.onSubmit,
    this.submitColor,
  });

  final String title;
  final String description;

  /// 입력칸 위 라벨 (예: 문의 내용)
  final String label;
  final String hint;
  final int maxLength;

  /// 지금 입력한 글자 수
  final int length;
  final ValueChanged<String> onChanged;
  final String submitLabel;

  /// null이면 버튼이 회색으로 꺼진다.
  final VoidCallback? onSubmit;

  /// 버튼 색 (기본은 파랑 그라데이션)
  final Color? submitColor;

  /// 디자인 기준 배경 딤(pMulk_1, 40%) 위로 시트를 올린다.
  static Future<T?> show<T>(BuildContext context, WidgetBuilder builder) =>
      showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        barrierColor: AppColors.pMulk_1.withValues(alpha: 0.4),
        builder: builder,
      );

  @override
  Widget build(BuildContext context) {
    return SheetFrame(
      title: title,
      description: description,
      children: [
        Column(
          crossAxisAlignment: .stretch,
          spacing: AppSpacing.s8,
          children: [
            Text(
              label,
              style: AppTextStyle.label.copyWith(fontWeight: FontWeight.w700),
            ),
            Container(
              height: 140.r,
              decoration: BoxDecoration(
                color: AppColors.fieldFill,
                borderRadius: .circular(AppRadius.r12),
                border: .all(color: AppColors.subL_3),
                boxShadow: const [AppShadow.input],
              ),
              padding: .symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s10,
              ),
              child: TextField(
                onChanged: onChanged,
                expands: true,
                maxLines: null,
                maxLength: maxLength,
                maxLengthEnforcement: MaxLengthEnforcement.enforced,
                textAlignVertical: .top,
                style: AppTextStyle.label.copyWith(
                  fontWeight: FontWeight.w400,
                  height: 1.6,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  counterText: '',
                  contentPadding: .zero,
                  border: InputBorder.none,
                  hintText: hint,
                  hintStyle: AppTextStyle.label.copyWith(
                    fontWeight: FontWeight.w400,
                    height: 1.6,
                    color: AppColors.subL_1,
                  ),
                ),
              ),
            ),
            Align(
              alignment: .centerRight,
              child: Text(
                '$length / $maxLength',
                style: AppTextStyle.micro.copyWith(
                  fontWeight: FontWeight.w400,
                  color: AppColors.subL_1,
                ),
              ),
            ),
          ],
        ),
        SubmitButton.small(
          title: submitLabel,
          color: submitColor,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}
