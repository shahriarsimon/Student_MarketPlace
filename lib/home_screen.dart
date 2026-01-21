import 'package:flutter/material.dart';
import 'add_edit_product_screen.dart';
import 'product_details_screen.dart';
import 'my_listings_screen.dart';
import 'profile_screen.dart';
import 'supabase_service.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _supabaseService = SupabaseService();
  late Future<List<Map<String, dynamic>>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = _supabaseService.getPosts();
  }

  void _refreshPosts() {
    setState(() {
      _postsFuture = _supabaseService.getPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> screens = [
      _buildHomeBody(),
      AddEditProductScreen(
        onBack: () {
          _refreshPosts();
          setState(() => _currentIndex = 0);
        },
      ),
      MyListingsScreen(
        onBack: () {
          _refreshPosts();
          setState(() => _currentIndex = 0);
        },
      ),
      ProfileScreen(onBack: () => setState(() => _currentIndex = 0)),
    ];

    return Scaffold(
      appBar: _currentIndex == 0
          ? AppBar(
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF3F51B5), Color(0xFF9C27B0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              title: Text('POST FEED', style: TextStyle(letterSpacing: 2)),
              actions: [
                IconButton(
                  icon: Icon(Icons.refresh_rounded),
                  onPressed: _refreshPosts,
                ),
              ],
            )
          : null,
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Color(0xFF151932),
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.05)),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          selectedItemColor: Color(0xFF9C27B0),
          unselectedItemColor: Colors.grey[500],
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_filled),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_box_rounded),
              label: 'Create',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.collections_bookmark_rounded),
              label: 'My Posts',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_circle_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeBody() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(20),
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withOpacity(0.2),
                  blurRadius: 20,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search books, notes, gadgets...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Colors.indigoAccent,
                ),
                fillColor: Color(0xFF151932),
              ),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _postsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final posts = snapshot.data ?? [];
              if (posts.isEmpty) {
                return Center(child: Text('No posts yet!'));
              }
              return RefreshIndicator(
                onRefresh: () async => _refreshPosts(),
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    final priceValue = post['price'] ?? 0;
                    final priceString = (priceValue as num).toStringAsFixed(2);
                    final sellerData = post['users'] as Map<String, dynamic>?;
                    final sellerName = sellerData?['full_name'] ?? 'Unknown';

                    return Padding(
                      padding: EdgeInsets.only(bottom: 20),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductDetailsScreen(
                                postId: post['id'],
                                title: post['title'],
                                price: '\$$priceString',
                                seller: sellerName,
                                category: post['category'],
                                description: post['description'] ?? '',
                                imageUrl: post['image_url'],
                              ),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 180,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(25),
                                  ),
                                ),
                                child: post['image_url'] != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(25),
                                        ),
                                        child: Image.network(
                                          post['image_url'],
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (
                                                context,
                                                error,
                                                stackTrace,
                                              ) => Center(
                                                child: Icon(
                                                  Icons.broken_image_rounded,
                                                  color: Colors.indigo[100],
                                                  size: 50,
                                                ),
                                              ),
                                        ),
                                      )
                                    : Icon(
                                        post['category'] == 'Notes'
                                            ? Icons.note_alt_rounded
                                            : post['category'] == 'Book'
                                            ? Icons.menu_book_rounded
                                            : Icons.devices_other_rounded,
                                        size: 60,
                                        color: Colors.indigo[300],
                                      ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.indigo[50],
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            post['category'],
                                            style: TextStyle(
                                              color: Colors.indigo,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        ShaderMask(
                                          shaderCallback: (bounds) =>
                                              LinearGradient(
                                                colors: [
                                                  Color(0xFF3F51B5),
                                                  Color(0xFF9C27B0),
                                                ],
                                              ).createShader(bounds),
                                          child: Text(
                                            '\$$priceString',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 20,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      post['title'],
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'by $sellerName',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
