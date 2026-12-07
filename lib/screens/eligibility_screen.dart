import 'package:flutter/material.dart';

import '../core/widgets/app_bottom_navigation_bar.dart';
import 'hospitals_screen.dart';

class EligibilityScreen extends StatefulWidget {
  const EligibilityScreen({super.key});

  static const routeName = '/eligibility';

  @override
  State<EligibilityScreen> createState() => _EligibilityScreenState();
}

class _EligibilityScreenState extends State<EligibilityScreen> {
  static const _teal = Color(0xFF119B8D);
  static const _darkTeal = Color(0xFF087F72);
  static const _ink = Color(0xFF153943);
  static const _muted = Color(0xFF71818A);
  static const _line = Color(0xFFDDE8EE);

  String? _lastDonation = 'first';
  bool? _hasCondition = false;
  bool? _feelsWell = true;

  bool get _isEligible =>
      _lastDonation != 'recent' && _hasCondition == false && _feelsWell == true;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FB),
        bottomNavigationBar: const AppBottomNavigationBar(
          selectedTab: AppBottomTab.home,
        ),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF7F9FB),
          foregroundColor: _ink,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            tooltip: 'رجوع',
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.chevron_right_rounded, size: 27),
          ),
          title: const Text(
            'التقييم الطبي المبدئي',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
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
      ),
    );
  }

  Widget _buildIntro() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7F5),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFA7DDD5)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'استبيان الأهلية السريع',
            style: TextStyle(
              color: _darkTeal,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 3),
          Text(
            'أسئلة بسيطة للتأكد من استعدادك للتبرع قبل التوجه للمستشفى.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionnaire() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 16, 15, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: _line),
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
          const Text(
            '١. متى كانت آخر مرة تبرعت فيها بالدم؟',
            style: TextStyle(
              color: _ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _lastDonation,
            isExpanded: true,
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _ink),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 4,
              ),
              filled: true,
              fillColor: const Color(0xFFFBFCFD),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: _line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: _line),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'first',
                child: Text('هذه أول مرة أتبرع فيها'),
              ),
              DropdownMenuItem(
                value: 'recent',
                child: Text('منذ أقل من ٣ أشهر'),
              ),
              DropdownMenuItem(
                value: 'overThreeMonths',
                child: Text('منذ ٣ أشهر أو أكثر'),
              ),
            ],
            onChanged: (value) => setState(() => _lastDonation = value),
          ),
          const SizedBox(height: 15),
          const Text(
            '٢. هل تعاني من أي أمراض مزمنة أو تتناول أدوية حاليًا؟',
            style: TextStyle(
              color: _ink,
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
          const Text(
            '٣. هل تشعر بصحة جيدة اليوم (لا توجد إنفلونزا أو حمى)؟',
            style: TextStyle(
              color: _ink,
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
                backgroundColor: _teal,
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
              child: const Text('عرض المستشفيات ومواعيد بنك الدم'),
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
              activeColor: _teal,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -3),
            ),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _ink, fontSize: 12),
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
    final color = eligible ? _teal : const Color(0xFF9B6A1E);
    final background = eligible
        ? const Color(0xFFEAF7F5)
        : const Color(0xFFFFF7E9);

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
            child: Text(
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
