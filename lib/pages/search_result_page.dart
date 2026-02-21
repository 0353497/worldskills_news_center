import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:worldskills_news_center/components/homepage_drawer.dart';
import 'package:worldskills_news_center/components/skills_highlight_news_dialog.dart';
import 'package:worldskills_news_center/components/skills_highlight_news_tile.dart';
import 'package:worldskills_news_center/services/json_reader.dart';

class SearchResultPage extends StatefulWidget {
  const SearchResultPage({
    super.key,
    required this.newsTitleQuery,
    required this.skillNameQuery,
    required this.startDate,
    required this.endDate,
  });

  final String newsTitleQuery;
  final String skillNameQuery;
  final DateTime startDate;
  final DateTime endDate;

  @override
  State<SearchResultPage> createState() => _SearchResultPageState();
}

class _SearchResultPageState extends State<SearchResultPage> {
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
    final normalizedTitleQuery = widget.newsTitleQuery.trim().toLowerCase();
    final normalizedSkillQuery = widget.skillNameQuery.trim().toLowerCase();
    final startOfDay = DateTime(
      widget.startDate.year,
      widget.startDate.month,
      widget.startDate.day,
    );
    final endOfDay = DateTime(
      widget.endDate.year,
      widget.endDate.month,
      widget.endDate.day,
      23,
      59,
      59,
      999,
    );

    return Scaffold(
      appBar: AppBar(title: Text("Search Results")),
      drawer: HomepageDrawer(),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait([
          JsonReader.readJson("assets/media-files/json_data/news_all.json"),
          JsonReader.readJson("assets/media-files/json_data/skills.json"),
        ]),
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!asyncSnapshot.hasData) {
            return Center(child: Text("No data"));
          }

          final allData = asyncSnapshot.data!;
          final newsData = allData[0] as List;
          final skillsData = allData[1] as List;

          final Map<String, String> skillNameById = {
            for (final skill in skillsData)
              skill["id"].toString(): skill["name"].toString(),
          };

          final filteredData = newsData.where((newsItem) {
            final title = newsItem["title"].toString();
            final skillId = newsItem["skill_id"].toString();
            final skillName = (skillNameById[skillId] ?? "").toLowerCase();
            final publishTime = _parsePublishTime(newsItem["publish_time"]);

            final matchTitle =
                normalizedTitleQuery.isEmpty ||
                title.toLowerCase().contains(normalizedTitleQuery);

            final matchSkill =
                normalizedSkillQuery.isEmpty ||
                skillName.contains(normalizedSkillQuery) ||
                skillId.toLowerCase().contains(normalizedSkillQuery);

            final matchDate =
                !publishTime.isBefore(startOfDay) &&
                !publishTime.isAfter(endOfDay);

            return matchTitle && matchSkill && matchDate;
          }).toList();

          if (filteredData.isEmpty) {
            return Center(child: Text("No matching news found"));
          }

          return ListView.builder(
            itemCount: filteredData.length,
            itemBuilder: (context, index) {
              final newsItem = filteredData[index];
              final publishTime = DateFormat(
                "HH:mm MMM dd, yyyy",
              ).format(_parsePublishTime(newsItem["publish_time"]));

              return SkillsHighlightNewsTile(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return SkillsHighlightNewsDialog(
                        publishTime: publishTime,
                        content: newsItem["content"].toString(),
                      );
                    },
                  );
                },
                title: newsItem["title"].toString(),
                indexLabel: "${index + 1}",
                publishTime: publishTime,
              );
            },
          );
        },
      ),
    );
  }
}
