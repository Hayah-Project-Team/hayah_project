import 'package:flutter/material.dart';

import '../core/strings/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_bottom_navigation_bar.dart';
import '../core/widgets/app_top_bar.dart';
import 'hospitals_screen.dart';

class EligibilityScreen extends StatefulWidget {
  const EligibilityScreen({super.key});

  static const routeName = '/eligibility';

  @override
  State<EligibilityScreen> createState() => _EligibilityScreenState();
}

class _EligibilityScreenState extends State<EligibilityScreen> {

  String? _lastDonation = 'first';
  bool? _hasCondition = false;
  bool? _feelsWell = true;

  bool get _isEligible =>
      _lastDonation != 'recent' && _hasCondition == false && _feelsWell == true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.page,
        bottomNavigationBar: const AppBottomNavigationBar(
          selectedTab: AppBottomTab.home,
        ),
        appBar: const AppTopBar(title: 'التقييم الطبي المبدئي', showBack: true),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              _buildIntro(),
              const SizedBox(height: 15),
              _buildQuestionnaire(),
            ],
          ),
        ),
    );
  }

  Widget _buildIntro() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.tealSoft,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Tr(
            'استبيان الأهلية السريع',
            style: TextStyle(
              color: AppColors.tealDeep,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 3),
          Tr(
            'أسئلة بسيطة للتأكد من استعدادك للتبرع قبل التوجه للمستشفى.',
            style: TextStyle(color: AppColors.inkMute, fontSize: 12, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionnaire() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 16, 15, 15),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A153943),
            blurRadius: 9,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Tr(
            '١. متى كانت آخر مرة تبرعت فيها بالدم؟',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _lastDonation,
            isExpanded: true,
            icon: Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.ink),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 4,
              ),
              filled: true,
              fillColor: AppColors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: AppColors.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: AppColors.line),
              ),
            ),
            items: [
              DropdownMenuItem(
                value: 'first',
                child: Tr('هذه أول مرة أتبرع فيها'),
              ),
              DropdownMenuItem(
                value: 'recent',
                child: Tr('منذ أقل من ٣ أشهر'),
              ),
              DropdownMenuItem(
                value: 'overThreeMonths',
                child: Tr('منذ ٣ أشهر أو أكثر'),
              ),
            ],
            onChanged: (value) => setState(() => _lastDonation = value),
          ),
          const SizedBox(height: 15),
          Tr(
            '٢. هل تعاني من أي أمراض مزمنة أو تتناول أدوية حاليًا؟',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          _buildRadioRow(
            value: _hasCondition,
            onChanged: (value) => setState(() => _hasCondition = value),
            yesLabel: 'نعم',
            noLabel: 'لا، الحمد لله',
          ),
          const SizedBox(height: 10),
          Tr(
            '٣. هل تشعر بصحة جيدة اليوم (لا توجد إنفلونزا أو حمى)؟',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          _buildRadioRow(
            value: _feelsWell,
            onChanged: (value) => setState(() => _feelsWell = value),
            yesLabel: 'نعم، بصحة جيدة',
            noLabel: 'لا',
          ),
          const SizedBox(height: 13),
          _buildEligibilityResult(),
          const SizedBox(height: 14),
          SizedBox(
            height: 46,
            child: FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HospitalsScreen()),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: const Color(0x33119B8D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              child: Tr('عرض المستشفيات ومواعيد بنك الدم'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioRow({
    required bool? value,
    required ValueChanged<bool?> onChanged,
    required String yesLabel,
    required String noLabel,
  }) {
    return RadioGroup<bool>(
      groupValue: value,
      onChanged: onChanged,
      child: Row(
        children: [
          _radioOption(
            label: noLabel,
            optionValue: false,
            onChanged: onChanged,
          ),
          const SizedBox(width: 8),
          _radioOption(
            label: yesLabel,
            optionValue: true,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _radioOption({
    required String label,
    required bool optionValue,
    required ValueChanged<bool?> onChanged,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => onChanged(optionValue),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Radio<bool>(
              value: optionValue,
              activeColor: AppColors.teal,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -3),
            ),
            Flexible(
              child: Tr(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.ink, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEligibilityResult() {
    final eligible = _isEligible;
    final message = eligible
        ? 'بناءً على إجاباتك، أنت مؤهل مبدئيًا للتبرع! وسيتم الفحص النهائي بالبنك.'
        : 'قد لا تكون مؤهلًا للتبرع حاليًا. استشر مختص بنك الدم لتقييم حالتك.';
    final color = eligible ? AppColors.teal : AppColors.warnInk;
    final background = eligible
        ? AppColors.tealSoft
        : AppColors.warnSoft;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(
            eligible ? Icons.check_circle_outline : Icons.info_outline,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Tr(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: color, fontSize: 11, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
