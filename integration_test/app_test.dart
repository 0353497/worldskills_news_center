import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:worldskills_news_center/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  group("WorldSkills News Center", () {
    int step = 1;
    testWidgets("", (tester) async {
      Future<void> logAndHold(String action) async {
        debugPrint('Step No: $step, $action');
        await Future<void>.delayed(const Duration(seconds: 10));
        step++;
      }

      await tester.pumpWidget(const MainApp());
      await tester.pumpAndSettle();
      await logAndHold("Application starts normally");

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await logAndHold("Open drawer menu by clicking the menu button");

      await tester.tap(find.text("Information and Communication Technology"));
      await tester.pumpAndSettle();
      await logAndHold(
        'Click the skill type "Information and Communication Technology"',
      );

      await tester.tap(find.text("Information Network Cabling"));
      await tester.pumpAndSettle();
      await logAndHold(
        'Show the Information Network Cabling News List by clicking "Information Network Cabling"',
      );

      final skillNewsList = find.byType(Scrollable);
      expect(skillNewsList, findsAtLeastNWidgets(1));
      await tester.scrollUntilVisible(
        find.textContaining("London"),
        500,
        scrollable: skillNewsList.first,
      );
      await tester.pumpAndSettle();
      await logAndHold(
        'Scroll the news list until there appeaars a piece of news with the title including "London"',
      );

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await logAndHold("Open drawer menu by clicking the menu button");

      await tester.tap(find.byKey(const Key('drawerSearchNowButton')));
      await tester.pumpAndSettle();
      await logAndHold('Click "Search Now" Button');

      await tester.enterText(
        find.byKey(const Key('drawerNewsTitleField')),
        "web",
      );
      await tester.pumpAndSettle();
      await logAndHold("Input text into the Input box of the new title");

      await tester.enterText(
        find.byKey(const Key('drawerSkillNameField')),
        "Mobile",
      );
      await tester.pumpAndSettle();
      await logAndHold("Input text into the Input box of skill");

      await tester.enterText(
        find.byKey(const Key('drawerStartDateField')),
        "03/21/2022",
      );
      await tester.enterText(
        find.byKey(const Key('drawerEndDateField')),
        "06/30/2022",
      );
      await tester.pumpAndSettle();
      await logAndHold(
        "Input start date and end dat into the input boxes of date",
      );

      await tester.tap(find.byKey(const Key('drawerSearchSubmitButton')));
      await tester.pumpAndSettle();
      await logAndHold("Click the search icon button");

      expect(find.text("No matching news found"), findsNothing);
      final searchResultList = find.byType(Scrollable);
      expect(searchResultList, findsAtLeastNWidgets(1));
      await tester.scrollUntilVisible(
        find.text("10"),
        500,
        scrollable: searchResultList.first,
      );
      await tester.pumpAndSettle();
      await logAndHold("Scroll the news list until the tenth news appears");

      await tester.tap(find.text("10"));
      await tester.pumpAndSettle();
      await logAndHold("Click the tenth news");

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await logAndHold('Click the "+" Button');

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await logAndHold("Click the close icon button");
    });
  });
}
