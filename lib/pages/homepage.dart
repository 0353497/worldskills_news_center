import 'package:flutter/material.dart';
import 'package:worldskills_news_center/components/homepage_drawer.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: const Text("Worldskill"),
      ),
      drawer: HomepageDrawer(),
      body: Center(
        child: Image.asset("assets/media-files/images/main_page_post.jpg"),
      ),
    );
  }
}
