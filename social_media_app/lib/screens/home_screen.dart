import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/colors.dart';
import 'all_dogs_screen.dart';
import 'tips_screen.dart';
import 'dog_memes_screen.dart';
import 'profile_screen.dart';
import 'messages_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedTab = "Home";
  List<Map<String, dynamic>> posts = [];
  XFile? selectedImage;
  TextEditingController captionController = TextEditingController();

  final List<Map<String, String>> registeredUsers = [
    {"name": "Juan Dela Cruz", "username": "juan_doglover"},
    {"name": "Maria Clara", "username": "maria_paws"},
    {"name": "Gemini Dog", "username": "gemini_puppy"},
    {"name": "Dog Lover", "username": "doglover123"},
    {"name": "Pawsome Friend", "username": "pawsome_01"},
  ];

  @override
  void initState() {
    super.initState();
    loadPosts();
    addSamplePosts();
  }

  // ✅ LOGOUT FUNCTION: Babalik sa Login Screen
  void handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Opsyonal: Linisin ang login session

    if (!mounted) return;

    // Pupunta sa Login at tatanggalin lahat ng previous screens sa history
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void addSamplePosts() {
    if (posts.isEmpty) {
      final samplePosts = [
        {
          "caption": "Golden retriever 🐕",
          "imageUrl":
              "https://images.unsplash.com/photo-1558788353-f76d92427f16",
          "likes": 0,
          "comments": ["Ang cute!"]
        },
        {
          "caption": "Dog meme 😂",
          "imageUrl":
              "https://images.unsplash.com/photo-1537151625747-768eb6cf92b2",
          "likes": 0,
          "comments": ["HAHAHA"]
        },
      ];
      posts.addAll(samplePosts);
    }
  }

  Future<void> loadPosts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? postsString = prefs.getString('posts');
    if (postsString != null) {
      final List decoded = jsonDecode(postsString);
      setState(() {
        posts = decoded.map<Map<String, dynamic>>((item) {
          return {
            'caption': item['caption'],
            'image': item['image'] != null ? XFile(item['image']) : null,
            'imageUrl': item['imageUrl'],
            'likes': item['likes'] ?? 0,
          };
        }).toList();
      });
    }
  }

  Future<void> savePosts() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> postsToSave = posts.map((post) {
      return {
        'caption': post['caption'],
        'image': post['image'] != null ? (post['image'] as XFile).path : null,
        'likes': post['likes'],
        'imageUrl': post['imageUrl'],
      };
    }).toList();
    await prefs.setString('posts', jsonEncode(postsToSave));
  }

  void createPost() {
    if (selectedImage == null && captionController.text.isEmpty) {
      showMessage("Add image or caption first");
      return;
    }
    setState(() {
      posts.insert(0, {
        "image": selectedImage,
        "caption": captionController.text,
        "likes": 0,
        "comments": []
      });
      selectedImage = null;
      captionController.clear();
    });
    savePosts();
    showMessage("Post created 🐶");
  }

  void handleLike(Map<String, dynamic> post) {
    setState(() {
      post["likes"] = (post["likes"] ?? 0) + 1;
    });
    savePosts();

    bool isAlreadyLiked =
        globalLikes.any((element) => element['caption'] == post['caption']);
    if (!isAlreadyLiked) {
      globalLikes.add({
        'image': post['imageUrl'] ?? (post['image'] as XFile?)?.path,
        'caption': post['caption']
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBeige,
      appBar: AppBar(
        backgroundColor: kTan,
        title: const Text("WarmSocial 🐶", style: TextStyle(color: kBrown)),
        centerTitle: true,
        elevation: 0,
        actions: [
          // ✅ RED LOGOUT BUTTON SA RIGHT SIDE
          TextButton.icon(
            onPressed: handleLogout,
            icon: const Icon(Icons.logout, color: Colors.red, size: 18),
            label: const Text("Logout",
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // Search Bar
          SearchAnchor(
            builder: (context, controller) => SearchBar(
              controller: controller,
              hintText: "Search friends...",
              onTap: () => controller.openView(),
              leading: const Icon(Icons.search, color: kBrown),
            ),
            suggestionsBuilder: (context, controller) {
              return registeredUsers.map((user) => ListTile(
                    title: Text(user['name']!),
                    onTap: () {
                      controller.closeView(user['name']);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ProfileScreen(userData: user)));
                    },
                  ));
            },
          ),
          const SizedBox(height: 16),

          // Posting Section (Profile button fixed)
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ProfileScreen())),
                child: const CircleAvatar(
                    backgroundColor: kBrown,
                    child: Icon(Icons.person, color: kBeige)),
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: TextField(
                      controller: captionController,
                      decoration: const InputDecoration(
                          hintText: "Share a paw-some moment...",
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12)))))),
              const SizedBox(width: 8),
              IconButton(
                  icon: const Icon(Icons.camera_alt, color: kBrown),
                  onPressed: () {}),
              ElevatedButton(
                  onPressed: createPost,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: kBrown, foregroundColor: kBeige),
                  child: const Text("Post")),
            ],
          ),

          const SizedBox(height: 16),

          // Categories
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                categoryButton("Home", () {}),
                categoryButton(
                    "All Dogs",
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AllDogsScreen()))),
                categoryButton(
                    "Tips",
                    () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const TipsScreen()))),
                IconButton(
                    icon: const Icon(Icons.message, color: kBrown),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MessagesScreen()))),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Feed
          ...posts.map((post) {
            return Card(
              color: kWhite,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              child: Column(
                children: [
                  const ListTile(
                    leading: CircleAvatar(
                        backgroundColor: kBrown,
                        child: Icon(Icons.person, color: kBeige)),
                    title: Text("Mica",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  if (post["imageUrl"] != null)
                    Image.network(post["imageUrl"],
                        height: 250, width: double.infinity, fit: BoxFit.cover),
                  Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(post["caption"] ?? "")),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Row(children: [
                        IconButton(
                          icon: const Icon(Icons.favorite, color: Colors.red),
                          onPressed: () => handleLike(post),
                        ),
                        Text("${post["likes"] ?? 0}"),
                      ]),
                      const Icon(Icons.comment, color: Colors.grey),
                      const Icon(Icons.share, color: Colors.grey),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget categoryButton(String text, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: kBrown, foregroundColor: kBeige),
          onPressed: onTap,
          child: Text(text)),
    );
  }
}
