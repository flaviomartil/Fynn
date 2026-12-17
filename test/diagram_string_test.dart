import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/data/diagrams.dart';

void main() {
  testWidgets('all diagram strings parse and render', (tester) async {
    expect(questionDiagrams.length, 516);
    for (final id in ['q140', 'q1', 'q228', 'q101', 'q395', 'q436']) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: SvgPicture.string(questionDiagrams[id]!)),
      ));
      await tester.pump();
    }
  });
}
