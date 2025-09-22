import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_1/pages/create_post_page.dart';
import 'package:flutter_1/pages/home_page.dart';
import 'package:url_launcher/url_launcher_string.dart';

class ItemDetailsPage extends StatefulWidget {
  final Map<String, dynamic> item;
  const ItemDetailsPage({super.key, required this.item});

  @override
  State<ItemDetailsPage> createState() => _ItemDetailsPageState();
}

class _ItemDetailsPageState extends State<ItemDetailsPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  bool isOwner = false;

  @override
  void initState() {
    super.initState();
    final currentUser = supabase.auth.currentUser;
    if (currentUser != null &&
        widget.item['user_id'] == currentUser.id) {
      isOwner = true;
    }
  }

  Future<void> _deletePost() async {
    try {
      await supabase.from('items').delete().eq('id', widget.item['id']);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Post deleted")));
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
            (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Error deleting post: $e")));
      }
    }
  }

  void launchUrl(String url) async {
    try {
      await launchUrlString(url);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open email client")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3C0061),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3C0061),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Item Details",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: widget.item['image_url'] != null
                  ? Image.network(widget.item['image_url'],
                      width: double.infinity, height: 200, fit: BoxFit.cover)
                  : Container(
                      width: double.infinity,
                      height: 200,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, size: 100),
                    ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.item['name'] ?? "Unnamed",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.item['description'] ?? "",
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              "Location: ${widget.item['location'] ?? ""}",
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              "Type: ${widget.item['type'] ?? ""}",
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              "Owner Email: ${widget.item['owner_email'] ?? ""}",
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 24),

            // Only show Contact Owner for non-owner
            if (!isOwner)
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.pink,
                    textStyle:
                        const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final email = widget.item['owner_email'];
                    if (email != null && email.isNotEmpty) {
                      final uri = Uri(
                        scheme: 'mailto',
                        path: email,
                        query: 'subject=Regarding your lost/found item',
                      );
                      launchUrl(uri.toString());
                    }
                  },
                  icon: const Icon(Icons.email),
                  label: const Text("Contact Owner"),
                ),
              ),

            // Only owner sees Update/Delete buttons
            if (isOwner)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink,
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CreatePostPage(item: widget.item),
                          ),
                        );
                      },
                      child: const Text("Update Post"),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink,
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _deletePost,
                      child: const Text("Delete Post"),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
