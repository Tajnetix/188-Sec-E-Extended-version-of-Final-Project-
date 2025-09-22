import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart'; 
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_1/pages/home_page.dart';
import 'package:flutter_1/pages/profile_page.dart';
import 'package:flutter_1/pages/settings_page.dart';

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  String _itemType = "Lost Item";
  String _itemName = "";
  String _description = "";
  String _location = "";
  File? _pickedImage; // mobile
  Uint8List? _webImage; // web
  String? _webFileName; // web

  /// Pick image (supports mobile and web)
  Future<void> _pickImage() async {
    if (kIsWeb) {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result != null && result.files.single.bytes != null) {
        setState(() {
          _webImage = result.files.single.bytes;
          _webFileName = result.files.single.name.replaceAll(' ', '_');
        });
      }
    } else {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        setState(() {
          _pickedImage = File(picked.path);
        });
      }
    }
  }

  /// Upload image to Supabase and return public URL
  Future<String?> _uploadImage() async {
    try {
      final storage = supabase.storage.from('item-images');
      const folder = 'images'; // folder inside bucket
      final fileName = kIsWeb
          ? (_webFileName ?? '${DateTime.now().millisecondsSinceEpoch}.jpg')
          : '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = '$folder/$fileName';

      if (kIsWeb && _webImage != null) {
        await storage.uploadBinary(
          filePath,
          _webImage!,
          fileOptions: const FileOptions(upsert: true),
        );
      } else if (!kIsWeb && _pickedImage != null) {
        await storage.upload(
          filePath,
          _pickedImage!,
          fileOptions: const FileOptions(upsert: true),
        );
      } else {
        return null; // No image selected
      }

      
      final url = storage.getPublicUrl(filePath);
      debugPrint('Image uploaded: $url');
      return url;
    } catch (e) {
      debugPrint("Image upload error: $e");
      return null;
    }
  }

  Future<void> _submitPost() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final currentUser = supabase.auth.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("You must be logged in")));
      return;
    }

    String? imageUrl;
    if (_pickedImage != null || _webImage != null) {
      imageUrl = await _uploadImage();
    }

    try {
      await supabase.from('items').insert({
        'user_id': currentUser.id,
        'type': _itemType,
        'name': _itemName,
        'description': _description,
        'location': _location,
        'image_url': imageUrl,
        'created_at': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Post created successfully!")));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    int _selectedIndex = 1;

    void _onItemTapped(int index) {
      switch (index) {
        case 0:
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => const HomePage()));
          break;
        case 1:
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

    return Scaffold(
      backgroundColor: const Color(0xFF3C0061),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3C0061),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          },
        ),
        title: const Text(
          "Create Post",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: _submitPost,
            child: const Text(
              "Post",
              style: TextStyle(color: Colors.pink, fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: _itemType,
                decoration: _inputDecoration("Item Type"),
                items: const [
                  DropdownMenuItem(value: "Lost Item", child: Text("Lost Item")),
                  DropdownMenuItem(value: "Found Item", child: Text("Found Item")),
                ],
                onChanged: (value) => setState(() => _itemType = value!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: _inputDecoration("Item Name").copyWith(
                  hintText: "e.g. iPhone, keys, wallet",
                ),
                validator: (value) => value!.isEmpty ? "Enter item name" : null,
                onSaved: (value) => _itemName = value!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: _inputDecoration("Description")
                    .copyWith(hintText: "Describe the item..."),
                maxLines: 3,
                validator: (value) => value!.isEmpty ? "Enter description" : null,
                onSaved: (value) => _description = value!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: _inputDecoration("Location")
                    .copyWith(hintText: "Where was it lost/found?"),
                validator: (value) => value!.isEmpty ? "Enter location" : null,
                onSaved: (value) => _location = value!,
              ),
              const SizedBox(height: 16),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _pickImage,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey),
                    ),
                    child: _pickedImage != null
                        ? Image.file(_pickedImage!, fit: BoxFit.cover)
                        : _webImage != null
                            ? Image.memory(_webImage!, fit: BoxFit.cover)
                            : const Center(child: Text("Upload image")),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.pink,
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

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      floatingLabelAlignment: FloatingLabelAlignment.start,
      labelStyle: const TextStyle(fontSize: 16, color: Colors.black),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.grey, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.grey, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
      floatingLabelStyle: const TextStyle(
        backgroundColor: Colors.white,
        color: Colors.black,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
