import 'package:asmolg/MainScreeens/CartPage.dart';
import 'package:asmolg/Provider/offline-online_status.dart';
import 'package:asmolg/SeeAllPage.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:marquee/marquee.dart';
import 'package:shimmer/shimmer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../AptitudeTopicPage.dart';

import '../subject.dart';

// Main Dashboard Screen
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final CollectionReference _departmentCollection =
  FirebaseFirestore.instance.collection('notes');
  final CollectionReference _carouselCollection =
  FirebaseFirestore.instance.collection('Carousel Ads');
  final CollectionReference _aptitudeCoursesCollection =
  FirebaseFirestore.instance.collection('aptitude');
  final DocumentReference _offerDocument =
  FirebaseFirestore.instance.collection('Miscellaneous').doc('SaleOffer');

  late List<AptitudeCard> aptitudeCourses = [];
  List<DepartmentCard> departmentCards = [];
  List<String> carouselImages = [];
  int _currentCarouselIndex = 0;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDepartments();
    fetchAptitudeCourses();
    fetchCarouselAds();
  }

  Future<void> fetchDepartments() async {
    try {
      final QuerySnapshot snapshot = await _departmentCollection.get();
      final List<DepartmentCard> departments = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>?;
        final String? imageUrl = data?['bannerUrl'];
        final String departmentName = data?['department'] ?? 'Unknown Department';

        return DepartmentCard(
          imageUrl: imageUrl ?? 'https://via.placeholder.com/150',
          departmentName: departmentName,
        );
      }).toList();

      setState(() {
        departmentCards = departments;
        _isLoading = false;
      });
    } catch (e) {
      print("Error fetching departments: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> fetchCarouselAds() async {
    try {
      final QuerySnapshot snapshot = await _carouselCollection.get();
      final List<String> ads = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>?;
        final String? imageUrl = data?['image'];
        return imageUrl ?? 'https://via.placeholder.com/350x150';
      }).toList();

      setState(() {
        carouselImages = ads;
      });
    } catch (e) {
      print("Error fetching carousel ads: $e");
    }
  }

  Future<void> fetchAptitudeCourses() async {
    try {
      final QuerySnapshot snapshot = await _aptitudeCoursesCollection.get();
      final List<AptitudeCard> courses = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>?;

        const String defaultImagePath = 'assets/tp.png';
        final String title = data?['course_name'] ?? 'Unknown Course';
        final String price = data?['price']?.toString() ?? 'Free';
        final String description = data?['description'] ?? 'No description available.';

        return AptitudeCard(
          imageUrl: defaultImagePath,
          title: title,
          price: price,
          description: description,
        );
      }).toList();

      setState(() {
        aptitudeCourses = courses;
        _isLoading = false;
      });
    } catch (e) {
      print("Error fetching aptitude courses: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: OfflineBanner(),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'ASMOLG',
          style: GoogleFonts.poppins(
            textStyle: const TextStyle(
              color: Color(0xFF1E3A8A),
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CartPage()),
                );
              },
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  const Icon(Icons.shopping_cart, color: Color(0xFF1E3A8A)),
                  ValueListenableBuilder<int>(
                    valueListenable: cartNotifier,
                    builder: (context, cartCount, child) {
                      return cartCount > 0
                          ? Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: Text(
                          '$cartCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                          : const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            fetchDepartments(),
            fetchAptitudeCourses(),
            fetchCarouselAds(),
          ]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sale Title with Marquee Animation
              _isLoading
                  ? _buildShimmerStrip()
                  : StreamBuilder<DocumentSnapshot>(
                stream: _offerDocument.snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data == null) {
                    return const SizedBox.shrink();
                  }
                  final data = snapshot.data!.data() as Map<String, dynamic>?;
                  final String? saleTitle = data?['Saletitle'];
                  final bool status = data?['status'] ?? false;

                  if (saleTitle == null || !status) {
                    return const SizedBox.shrink();
                  }

                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    height: 50,
                    child: Marquee(
                      text: "  🎓  " + saleTitle + "  🎓  ",
                      style: GoogleFonts.poppins(
                        textStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 16.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      scrollAxis: Axis.horizontal,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      blankSpace: 50.0,
                      velocity: 50.0,
                    ),
                  );
                },
              ),

              // Welcome Message
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
                child: Text(
                  'Welcome back, Student!',
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                child: Text(
                  'Continue your learning journey',
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              ),

              // Carousel Section
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: _isLoading
                    ? _buildShimmerCarousel()
                    : Column(
                  children: [
                    CarouselSlider(
                      options: CarouselOptions(
                        height: 200.0,
                        autoPlay: true,
                        enlargeCenterPage: true,
                        enableInfiniteScroll: true,
                        autoPlayInterval: const Duration(seconds: 3),
                        onPageChanged: (index, reason) {
                          setState(() {
                            _currentCarouselIndex = index;
                          });
                        },
                      ),
                      items: carouselImages.map((imageUrl) {
                        return Builder(
                          builder: (BuildContext context) {
                            return Container(
                              width: MediaQuery.of(context).size.width,
                              margin: const EdgeInsets.symmetric(horizontal: 1.0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    spreadRadius: 1,
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10.0),
                                child: Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      height: 200,
                                      color: Colors.grey[200],
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          value: loadingProgress.expectedTotalBytes != null
                                              ? loadingProgress.cumulativeBytesLoaded /
                                              loadingProgress.expectedTotalBytes!
                                              : null,
                                          color: Color(0xFF1E3A8A),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 10),
                    // Carousel Indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: carouselImages.asMap().entries.map((entry) {
                        return Container(
                          width: 8.0,
                          height: 8.0,
                          margin: EdgeInsets.symmetric(horizontal: 3.0),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _currentCarouselIndex == entry.key
                                ? Color(0xFF1E3A8A)
                                : Colors.grey.shade400,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              // Departments Section
              _buildSectionHeader(
                title: 'Engineering',
                icon: Icons.school,
                onSeeAllPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SeeAllPage(
                        title: 'Engineering Departments',
                        items: departmentCards,
                      ),
                    ),
                  );
                },
              ),
              _isLoading
                  ? _buildShimmerGrid()
                  : _buildHorizontalList(departmentCards, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SeeAllPage(
                      title: 'Engineering Departments',
                      items: departmentCards,
                    ),
                  ),
                );
              }),

              // Placement Material Section
              _buildSectionHeader(
                title: 'Placement Material',
                icon: Icons.lightbulb,
                onSeeAllPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SeeAllPage(
                        title: 'Placement Material',
                        items: aptitudeCourses,
                      ),
                    ),
                  );
                },
              ),
              _isLoading
                  ? _buildShimmerGrid()
                  : _buildHorizontalList(aptitudeCourses, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SeeAllPage(
                      title: 'Placement Material',
                      items: aptitudeCourses,
                    ),
                  ),
                );
              }),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerStrip() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 50,
        color: Colors.grey.shade300,
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: List.generate(3, (index) {
          return Expanded(
            child: Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(
                margin: const EdgeInsets.only(right: 16.0),
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildShimmerCarousel() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 200,
        margin: const EdgeInsets.symmetric(horizontal: 16.0),
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(15.0),
        ),
      ),
    );
  }

  Padding _buildSectionHeader({
    required String title,
    required IconData icon,
    required VoidCallback onSeeAllPressed
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: Color(0xFF1E3A8A),
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: onSeeAllPressed,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Text(
                    'See All',
                    style: GoogleFonts.poppins(
                      textStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: Color(0xFF1E3A8A),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Container _buildHorizontalList(List<dynamic> items, VoidCallback onSeeAllPressed) {
    return Container(
      height: 210,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: items.length > 5 ? 6 : items.length,
        itemBuilder: (context, index) {
          if (index == 5) {
            // Display "See All" button after 5 items
            return GestureDetector(
              onTap: onSeeAllPressed,
              child: Container(
                width: 80,
                decoration: BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFFBFDBFE), width: 1),
                ),
                margin: EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Color(0xFF1E3A8A),
                        shape: BoxShape.circle,
                      ),
                      padding: EdgeInsets.all(10),
                      child: Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'View All',
                      style: GoogleFonts.poppins(
                        textStyle: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1E3A8A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else {
            return Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: items[index] as Widget,
            );
          }
        },
      ),
    );
  }
}

// AptitudeCard Widget with fixed overflow issues
class AptitudeCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String price;
  final String description;

  const AptitudeCard({
    Key? key,
    required this.imageUrl,
    required this.title,
    required this.price,
    required this.description,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AptitudeTopicPage(
              aptitudeName: title,
            ),
          ),
        );
      },
      child: Container(
        width: 170,
        height: 200, // Fixed total height to prevent overflow
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Use min size to prevent expansion
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section with fixed height
            SizedBox(
              height: 110,
              width: double.infinity,
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12.0),
                      topRight: Radius.circular(12.0),
                    ),
                    child: Image.asset(
                      imageUrl,
                      height: 110,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Free',
                        style: GoogleFonts.poppins(
                          textStyle: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Content section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // Prevent vertical expansion
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          textStyle: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min, // Prevent horizontal expansion
                      children: [
                        Icon(
                          Icons.play_circle_outline,
                          size: 16,
                          color: Color(0xFF1E3A8A),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Start Learning',
                          style: GoogleFonts.poppins(
                            textStyle: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF1E3A8A),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// DepartmentCard Widget with fixed overflow issues
class DepartmentCard extends StatelessWidget {
  final String imageUrl;
  final String departmentName;

  const DepartmentCard({
    Key? key,
    required this.imageUrl,
    required this.departmentName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SubjectPage(departmentName: departmentName),
          ),
        );
      },
      child: Container(
        width: 170,
        height: 200, // Fixed total height to prevent overflow
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Use min size to prevent expansion
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section with fixed height
            SizedBox(
              height: 110,
              width: double.infinity,
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12.0),
                      topRight: Radius.circular(12.0),
                    ),
                    child: Image.network(
                      imageUrl,
                      height: 110,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      // Error handling for network images
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 110,
                          color: Colors.grey[200],
                          child: Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: Colors.grey[400],
                              size: 32,
                            ),
                          ),
                        );
                      },
                      // Loading placeholder
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 110,
                          color: Colors.grey[200],
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                                  : null,
                              color: Color(0xFF1E3A8A),
                              strokeWidth: 2.0,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Gradient overlay for better contrast with text
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12.0),
                      topRight: Radius.circular(12.0),
                    ),
                    child: Container(
                      height: 110,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.3),
                          ],
                          stops: [0.6, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Content section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // Prevent vertical expansion
                  children: [
                    Expanded(
                      child: Text(
                        departmentName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          textStyle: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min, // Prevent horizontal expansion
                      children: [
                        Icon(
                          Icons.menu_book_outlined,
                          size: 16,
                          color: Color(0xFF1E3A8A),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'View Subjects',
                          style: GoogleFonts.poppins(
                            textStyle: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF1E3A8A),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Horizontal list with revised height to match the card height
Container _buildHorizontalList(List<dynamic> items, VoidCallback onSeeAllPressed) {
  return Container(
    height: 216, // Adjusted to accommodate the card height (200) + vertical margins (16)
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      itemCount: items.length > 5 ? 6 : items.length,
      itemBuilder: (context, index) {
        if (index == 5) {
          // Display "See All" button after 5 items
          return GestureDetector(
            onTap: onSeeAllPressed,
            child: Container(
              width: 80,
              margin: EdgeInsets.symmetric(vertical: 8), // Match the card's vertical margin
              decoration: BoxDecoration(
                color: Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFFBFDBFE), width: 1),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Color(0xFF1E3A8A),
                      shape: BoxShape.circle,
                    ),
                    padding: EdgeInsets.all(10),
                    child: Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'View All',
                    style: GoogleFonts.poppins(
                      textStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          return Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: items[index] as Widget,
          );
        }
      },
    ),
  );
}







// Cart notifier (simulated implementation)
final ValueNotifier<int> cartNotifier = ValueNotifier<int>(0);

// Stream for connectivity status (simulated implementation)
final Stream<bool> connectivityStream = Stream.periodic(
    Duration(seconds: 1), (_) => true);  // Always return online for this example