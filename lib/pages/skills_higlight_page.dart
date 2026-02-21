import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:worldskills_news_center/components/homepage_drawer.dart';
import 'package:worldskills_news_center/components/skills_highlight_news_dialog.dart';
import 'package:worldskills_news_center/components/skills_highlight_news_tile.dart';
import 'package:worldskills_news_center/services/json_reader.dart';

class SkillsHiglightPage extends StatelessWidget {
  const SkillsHiglightPage({super.key, required this.skillId});
  final String skillId;

  DateTime _parsePublishTime(dynamic value) {
    if (value is int) {
      return value > 1000000000000
          ? DateTime.fromMillisecondsSinceEpoch(value)
          : DateTime.fromMillisecondsSinceEpoch(value * 1000);
    }

    if (value is num) {
      final intValue = value.toInt();
      return intValue > 1000000000000
          ? DateTime.fromMillisecondsSinceEpoch(intValue)
          : DateTime.fromMillisecondsSinceEpoch(intValue * 1000);
    }

    final raw = value?.toString().trim() ?? "";
    final epochValue = int.tryParse(raw);

    if (epochValue != null) {
      return epochValue > 1000000000000
          ? DateTime.fromMillisecondsSinceEpoch(epochValue)
          : DateTime.fromMillisecondsSinceEpoch(epochValue * 1000);
    }

    return DateTime.parse(raw);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      drawer: HomepageDrawer(),
      body: FutureBuilder(
        future: JsonReader.readJson(
          "assets/media-files/json_data/news_all.json",
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return Center(child: Text("No data"));
          }
          final data = snapshot.data as List;
          final filteredItems = data
              .where((news) => news["skill_id"] == skillId)
              .toList();
          return ListView.builder(
            itemCount: filteredItems.length,
            itemBuilder: (context, index) {
              final newsitem = filteredItems[index];
              return SkillsHighlightNewsTile(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return SkillsHighlightNewsDialog(
                        publishTime: DateFormat(
                          "HH:mm MMM dd, yyyy",
                        ).format(_parsePublishTime(newsitem["publish_time"])),
                        content: newsitem["content"].toString(),
                      );
                    },
                  );
                },
                title: newsitem["title"].toString(),
                indexLabel: "${index + 1}",
                publishTime: DateFormat(
                  "HH:mm MMM dd, yyyy",
                ).format(_parsePublishTime(newsitem["publish_time"])),
              );
            },
          );
        },
      ),
    );
  }
}
