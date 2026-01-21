import 'package:flutter/material.dart';
import 'add_edit_product_screen.dart';
import 'supabase_service.dart';

class MyListingsScreen extends StatefulWidget {
  MyListingsScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  final _supabaseService = SupabaseService();
  late Future<List<Map<String, dynamic>>> _myPostsFuture;

  @override
  void initState() {
    super.initState();
    _refreshPosts();
  }

  void _refreshPosts() {
    setState(() {
      _myPostsFuture = _supabaseService.getMyPosts();
    });
  }

  Future<void> _deletePost(String postId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF151932),
        title: Text('Delete Post', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to delete this post?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _supabaseService.deletePost(postId);
      _refreshPosts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppBar(
          title: Text('MY LISTINGS', style: TextStyle(letterSpacing: 2)),
          leading: widget.onBack != null
              ? IconButton(
                  icon: Icon(Icons.arrow_back_ios_new_rounded),
                  onPressed: widget.onBack,
                )
              : null,
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _myPostsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final posts = snapshot.data ?? [];
              if (posts.isEmpty) {
                return Center(child: Text('You haven\'t posted anything yet!'));
              }
              return ListView.builder(
                padding: EdgeInsets.all(20),
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];
                  final priceValue = post['price'] ?? 0;
                  final priceString = (priceValue as num).toStringAsFixed(2);

                  return Container(
                    margin: EdgeInsets.only(bottom: 16),
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Color(0xFF151932),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: (post['image_url'] != null)
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.network(
                                    post['image_url'],
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Icon(
                                  post['category'] == 'Book'
                                      ? Icons.book_rounded
                                      : post['category'] == 'Notes'
                                      ? Icons.note_rounded
                                      : Icons.devices_other_rounded,
                                  color: Colors.indigoAccent,
                                ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post['title'],
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '\$$priceString',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00BCD4),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.mode_edit_outline_rounded,
                            color: Colors.indigoAccent,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddEditProductScreen(
                                  postId: post['id'],
                                  existingTitle: post['title'],
                                  existingPrice: priceString,
                                  existingDescription: post['description'],
                                  existingCategory: post['category'],
                                  existingImageUrl: post['image_url'],
                                  onBack: () {
                                    Navigator.pop(context);
                                    _refreshPosts();
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_sweep_rounded,
                            color: Colors.redAccent.withOpacity(0.6),
                          ),
                          onPressed: () => _deletePost(post['id']),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
