import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_1/pages/create_post_page.dart';
import 'package:flutter_1/pages/profile_page.dart';
import 'package:flutter_1/pages/settings_page.dart';
import 'package:flutter_1/pages/item_details_page.dart';
import 'package:flutter_1/pages/notification_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final SupabaseClient supabase = Supabase.instance.client;

  String filterType = "All"; // Default: show all items
  String searchQuery = "";
  int _selectedIndex = 0;

  Future<List<Map<String, dynamic>>> fetchItems() async {
    try {
      final items = await supabase
          .from('items')
          .select()
          .order('created_at', ascending: false);

      List<Map<String, dynamic>> result = [];

      for (var item in items) {
        // Fetch email for each item
        final profile = await supabase
            .from('profiles')
            .select('email')
            .eq('id', item['user_id'])
            .maybeSingle();

        result.add({
          ...item,
          'owner_email': profile != null ? profile['email'] : '',
        });
      }

      // Apply filter
      if (filterType != "All") {
        result = result.where((i) => i['type'] == filterType).toList();
      }

      // Apply search
      if (searchQuery.isNotEmpty) {
        result = result
            .where((i) =>
                i['name']?.toString().toLowerCase().contains(searchQuery) ??
                false)
            .toList();
      }

      return result;
    } catch (e) {
      debugPrint("Error fetching items: $e");
      return [];
    }
  }

  void _onNavTap(int index) {
    switch (index) {
      case 0:
        setState(() {}); // refresh
        break;
      case 1:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const CreatePostPage()));
        break;
      case 2:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const ProfilePage()));
        break;
      case 3:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const SettingsPage()));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3C0061),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3C0061),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset("assets/images/applogo.png", height: 30),
            const SizedBox(width: 8),
            const Text(
              "Lost & Found",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
  icon: const Icon(Icons.notifications, color: Colors.white),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationPage()),
    );
  },
),

          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Filter buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildFilterButton("All"),
                _buildFilterButton("Lost Item"),
                _buildFilterButton("Found Item"),
              ],
            ),
          ),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (value) =>
                  setState(() => searchQuery = value.trim().toLowerCase()),
              style: const TextStyle(color: Color(0xFF6A0DAD)),
              decoration: InputDecoration(
                hintText: "Search items...",
                hintStyle: const TextStyle(color: Colors.black54),
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search, color: Colors.black54),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Item list
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: fetchItems(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                      child: CircularProgressIndicator(color: Colors.white));
                }

                final items = snapshot.data!;
                if (items.isEmpty) {
                  return const Center(
                    child: Text(
                      "No items found",
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _buildItemCard(item);
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        selectedItemColor: const Color(0xFFE91E63),
        unselectedItemColor: Colors.white,
        backgroundColor: const Color(0xFF3C0061),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: "Create Post"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String type) {
    bool isSelected = filterType == type;
    return ElevatedButton(
      onPressed: () => setState(() => filterType = type),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? const Color(0xFFE91E63) : Colors.white,
        foregroundColor: isSelected ? Colors.white : const Color(0xFFE91E63),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      child: Text(type),
    );
  }

  Widget _buildItemCard(Map<String, dynamic> item) {
    String displayTime = "";
    if (item['created_at'] != null) {
      DateTime dt = DateTime.parse(item['created_at']);
      int hour = dt.hour;
      String amPm = hour >= 12 ? "PM" : "AM";
      hour = hour % 12 == 0 ? 12 : hour % 12;
      displayTime =
          "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} "
          "${hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $amPm";
    }

    return Card(
      color: const Color(0xFF6A0DAD),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 5,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ItemDetailsPage(item: item),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: item['image_url'] != null && item['image_url'].toString().isNotEmpty
                    ? Image.network(
                        item['image_url'],
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                              width: 90,
                              height: 90,
                              color: Colors.black26,
                              child: const Icon(Icons.broken_image,
                                  size: 50, color: Colors.white),
                            ),
                      )
                    : Container(
                        width: 90,
                        height: 90,
                        color: Colors.black26,
                        child: const Icon(Icons.image,
                            size: 50, color: Colors.white),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name'] ?? "Unnamed",
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['description'] ?? "",
                      style: const TextStyle(color: Colors.white70),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 16, color: Colors.white70),
                        const SizedBox(width: 4),
                        Text(
                          displayTime,
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
