import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import '../screens/question_bank_screen.dart';
import '../state/question_of_day.dart';

const _raised = Color(0xFF19191C);
const _surface = Color(0xFF111113);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);

/// Today's question, one tap away from its sample answer.
/// Same card style as the Quick mock card on Home.
class QuestionOfDayCard extends StatelessWidget {
  const QuestionOfDayCard({super.key});

  @override
  Widget build(BuildContext context) {
    final question = questionOfTheDay();
    return Material(
      color: _raised,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'question_detail'), builder: (_) => QuestionDetailScreen(question: question))),
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: _border)),
          child: Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.lightbulb_outline_rounded, color: _silver)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('QUESTION OF THE DAY', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.7, fontWeight: FontWeight.w600)),
                const SizedBox(height: 5),
                Text(question.question, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _white, fontSize: 13, height: 1.35, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('${placementSections[int.parse(question.section)].name}  ·  ${question.difficulty.toUpperCase()}', style: const TextStyle(color: _muted, fontSize: 10)),
              ]),
            ),
            const Icon(Icons.arrow_forward_rounded, color: _silver, size: 17),
          ]),
        ),
      ),
    );
  }
}
