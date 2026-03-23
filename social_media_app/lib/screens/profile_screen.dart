import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/colors.dart';

class ProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;
  const ProfileScreen({super.key, this.userData});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

// 🌐 Global list para sa Likes (Dito mapupunta ang nilike mo sa Home)
List<Map<String, dynamic>> globalLikes = [];

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> posts = [
    {'image': 'assets/images/post1.jpg', 'caption': 'My dog is cute!'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  Widget buildImage(dynamic imgSource) {
    if (imgSource == null) return Container(color: Colors.grey);
    if (imgSource is String) {
      if (imgSource.startsWith('http'))
        return Image.network(imgSource, fit: BoxFit.cover);
      if (imgSource.startsWith('assets/'))
        return Image.asset(imgSource, fit: BoxFit.cover);
      return Image.file(File(imgSource), fit: BoxFit.cover);
    }
    return Container(color: Colors.grey);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBeige,
      appBar: AppBar(backgroundColor: kTan, title: const Text("Profile")),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const CircleAvatar(
              radius: 50,
              backgroundColor: kBrown,
              child: Icon(Icons.person, size: 50, color: kBeige)),
          const SizedBox(height: 10),
          const Text("Mica ✨",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          TabBar(
            controller: _tabController,
            labelColor: kBrown,
            indicatorColor: kBrown,
            tabs: const [
              Tab(icon: Icon(Icons.grid_on), text: "Posts"),
              Tab(icon: Icon(Icons.bookmark), text: "Favorites"),
              Tab(icon: Icon(Icons.favorite), text: "Likes"),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                buildGrid(posts),
                buildGrid([]), // Favorites
                buildGrid(
                    globalLikes), // ✅ Dito na makikita yung mga ni-like mo sa Home
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildGrid(List<Map<String, dynamic>> items) {
    if (items.isEmpty) return const Center(child: Text("No items yet 🐾"));
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, crossAxisSpacing: 5, mainAxisSpacing: 5),
      itemBuilder: (context, index) => buildImage(items[index]['image']),
    );
  }
}
