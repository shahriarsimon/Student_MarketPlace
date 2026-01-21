import 'package:flutter/material.dart';
import 'supabase_service.dart';

class ProductDetailsScreen extends StatefulWidget {
  ProductDetailsScreen({
    super.key,
    required this.postId,
    required this.title,
    required this.price,
    required this.seller,
    required this.category,
    required this.description,
    this.imageUrl,
  });

  final String postId;
  final String title;
  final String price;
  final String seller;
  final String category;
  final String description;
  final String? imageUrl;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final _supabaseService = SupabaseService();
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  Future<void> _checkIfFavorite() async {
    final result = await _supabaseService.isFavorite(widget.postId);
    if (mounted) {
      setState(() => isFavorite = result);
    }
  }

  Future<void> _toggleFavorite() async {
    setState(() => isFavorite = !isFavorite);
    await _supabaseService.toggleFavorite(widget.postId, isFavorite);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0E21), Color(0xFF151932)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.1),
                      child: IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Spacer(),
                    CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.1),
                      child: IconButton(
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFavorite ? Colors.redAccent : Colors.white,
                          size: 20,
                        ),
                        onPressed: _toggleFavorite,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Container(
                        height: 250,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Color(0xFF151932),
                          borderRadius: BorderRadius.circular(40),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black38,
                              blurRadius: 20,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: widget.imageUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(40),
                                child: Image.network(
                                  widget.imageUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Center(
                                        child: Icon(
                                          Icons.broken_image_rounded,
                                          color: Colors.indigoAccent,
                                          size: 80,
                                        ),
                                      ),
                                ),
                              )
                            : Icon(
                                widget.category == 'Notes'
                                    ? Icons.note_alt_rounded
                                    : widget.category == 'Book'
                                    ? Icons.menu_book_rounded
                                    : Icons.devices_other_rounded,
                                size: 100,
                                color: Colors.indigoAccent,
                              ),
                      ),
                      SizedBox(height: 32),
                      Container(
                        padding: EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(35),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF3F51B5),
                                        Color(0xFF9C27B0),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    widget.category.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [
                                      Color(0xFF3F51B5),
                                      Color(0xFF00BCD4),
                                    ],
                                  ).createShader(bounds),
                                  child: Text(
                                    widget.price,
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            Text(
                              widget.title,
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  Icons.account_circle_rounded,
                                  color: Colors.grey[500],
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  widget.seller,
                                  style: TextStyle(color: Colors.grey[400]),
                                ),
                              ],
                            ),
                            SizedBox(height: 32),
                            Text(
                              'DESCRIPTION',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.indigoAccent,
                              ),
                            ),
                            SizedBox(height: 12),
                            Text(
                              widget.description.isEmpty
                                  ? 'No description provided.'
                                  : widget.description,
                              style: TextStyle(
                                color: Colors.grey[300],
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: 40),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildActionButton(
                                    'CONTACT',
                                    Icons.message_rounded,
                                    true,
                                  ),
                                ),
                                if (widget.category == 'Notes') ...[
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: _buildActionButton(
                                      'DOWNLOAD',
                                      Icons.download_rounded,
                                      false,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, bool isPrimary) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isPrimary
            ? LinearGradient(colors: [Color(0xFF3F51B5), Color(0xFF9C27B0)])
            : null,
        border: isPrimary ? null : Border.all(color: Colors.indigoAccent),
      ),
      child: ElevatedButton.icon(
        onPressed: () {},
        icon: Icon(icon, color: Colors.white, size: 20),
        label: Text(
          label,
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
