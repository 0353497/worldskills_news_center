import 'package:flutter/material.dart';
import 'package:worldskills_news_center/pages/homepage.dart';
import 'package:worldskills_news_center/pages/search_result_page.dart';
import 'package:worldskills_news_center/pages/skills_higlight_page.dart';
import 'package:worldskills_news_center/services/json_reader.dart';

class HomepageDrawer extends StatefulWidget {
  const HomepageDrawer({super.key});

  @override
  State<HomepageDrawer> createState() => _HomepageDrawerState();
}

class _HomepageDrawerState extends State<HomepageDrawer> {
  static const searchNowButtonKey = Key('drawerSearchNowButton');
  static const newsTitleFieldKey = Key('drawerNewsTitleField');
  static const skillNameFieldKey = Key('drawerSkillNameField');
  static const startDateFieldKey = Key('drawerStartDateField');
  static const endDateFieldKey = Key('drawerEndDateField');
  static const searchSubmitButtonKey = Key('drawerSearchSubmitButton');

  final TextEditingController newsTitleController = TextEditingController();
  final TextEditingController skillNameController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  DateTime? _tryParseDate(String value) {
    final isoDate = DateTime.tryParse(value);
    if (isoDate != null) {
      return isoDate;
    }

    final parts = value.split('/');
    if (parts.length != 3) {
      return null;
    }

    final month = int.tryParse(parts[0]);
    final day = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (month == null || day == null || year == null) {
      return null;
    }

    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }

  Future<List<dynamic>> _loadDrawerData() {
    return Future.wait([
      JsonReader.readJson("assets/media-files/json_data/skills_types.json"),
      JsonReader.readJson("assets/media-files/json_data/skills.json"),
    ]);
  }

  bool isSearching = false;
  final GlobalKey<FormState> formkey = GlobalKey();
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: isSearching
          ? searchField()
          : FutureBuilder(
              future: _loadDrawerData(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData) {
                  return const Center(child: Text("no data"));
                }

                final drawerData = snapshot.data as List<dynamic>;
                final skillsTypeData = drawerData[0] as Map<String, dynamic>;
                final skillsData = drawerData[1] as List<dynamic>;

                final skillsTypeList =
                    skillsTypeData["skills_type"] as List<dynamic>;
                final skillsById = <String, Map<String, dynamic>>{
                  for (final skill in skillsData)
                    (skill["id"] as String): skill as Map<String, dynamic>,
                };

                return Column(
                  children: [
                    ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Homepage(),
                        ),
                      ),
                      title: const Text("homepage"),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: skillsTypeList.length,
                        itemBuilder: (context, index) {
                          final skillType =
                              skillsTypeList[index] as Map<String, dynamic>;
                          final skillIds = skillType["skills"] as List<dynamic>;

                          return ExpansionTile(
                            title: Text(skillType["name"] as String),
                            children: skillIds
                                .map((skillId) {
                                  final skill = skillsById[skillId as String];
                                  if (skill == null) {
                                    return null;
                                  }

                                  return ListTile(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => SkillsHiglightPage(
                                            skillId: skillId,
                                          ),
                                        ),
                                      );
                                    },
                                    title: Text(skill["name"] as String),
                                  );
                                })
                                .whereType<Widget>()
                                .toList(),
                          );
                        },
                      ),
                    ),
                    ElevatedButton(
                      key: searchNowButtonKey,
                      onPressed: () {
                        setState(() {
                          isSearching = !isSearching;
                        });
                      },
                      child: Text("Search Now"),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget searchField() {
    return Center(
      child: Form(
        key: formkey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              SizedBox(
                height: 50,
                child: TextFormField(
                  key: newsTitleFieldKey,
                  controller: newsTitleController,
                  validator: (value) {
                    if (value == null) return "required";
                    if (value.isEmpty) return "required";
                    if (value.length > 10) return "1-10 characters";
                    return null;
                  },
                  decoration: InputDecoration(hintText: "News title"),
                ),
              ),
              SizedBox(
                height: 50,
                child: TextFormField(
                  key: skillNameFieldKey,
                  controller: skillNameController,
                  validator: (value) {
                    if (value == null) return "required";
                    if (value.isEmpty) return "required";
                    if (value.length > 10 || value.length < 3) {
                      return "3-10 characters";
                    }
                    return null;
                  },
                  decoration: InputDecoration(hintText: "Skill name"),
                ),
              ),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: startDateFieldKey,
                      controller: startDateController,
                      validator: (value) {
                        if (value == null) return "required";
                        if (value.isEmpty) return "required";
                        if (_tryParseDate(value) == null) {
                          return "not a valid datetime";
                        }
                        return null;
                      },
                      decoration: InputDecoration(hintText: "Start Date"),
                    ),
                  ),
                  Expanded(
                    child: TextFormField(
                      key: endDateFieldKey,
                      controller: endDateController,
                      validator: (value) {
                        if (value == null) return "required";
                        if (value.isEmpty) return "required";
                        if (_tryParseDate(value) == null) {
                          return "not a valid datetime";
                        }
                        return null;
                      },
                      decoration: InputDecoration(hintText: "End Date"),
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  if (formkey.currentState?.validate() ?? false) {
                    final parsedStartDate = _tryParseDate(
                      startDateController.value.text,
                    );
                    final parsedEndDate = _tryParseDate(
                      endDateController.value.text,
                    );
                    if (parsedStartDate == null || parsedEndDate == null) {
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SearchResultPage(
                          newsTitleQuery: newsTitleController.value.text,
                          skillNameQuery: skillNameController.value.text,
                          startDate: parsedStartDate,
                          endDate: parsedEndDate,
                        ),
                      ),
                    );
                  }
                },
                key: searchSubmitButtonKey,
                icon: Icon(Icons.search),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
