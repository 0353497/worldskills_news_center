import 'package:flutter/material.dart';

class SkillsHighlightNewsTile extends StatelessWidget {
  const SkillsHighlightNewsTile({
    super.key,
    required this.onTap,
    required this.title,
    required this.indexLabel,
    required this.publishTime,
  });

  final VoidCallback onTap;
  final String title;
  final String indexLabel;
  final String publishTime;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: Text(title),
      leading: Text(indexLabel),
      trailing: Text(publishTime),
    );
  }
}
