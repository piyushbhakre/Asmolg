import 'package:asmolg/MainScreeens/CartPage.dart';
import 'package:asmolg/MainScreeens/NotesPage.dart';
import 'package:asmolg/MainScreeens/contentPreview.dart';
import 'package:asmolg/MainScreeens/homepage.dart';
import 'package:asmolg/Provider/NotificationController.dart';
import 'package:asmolg/Provider/offline-online_status.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shimmer/shimmer.dart';
import 'Provider/CartState.dart';

class SubjectPage extends StatefulWidget {
  final String departmentName;

  const SubjectPage({Key? key, required this.departmentName}) : super(key: key);

  @override
  _SubjectPageState createState() => _SubjectPageState();
}

class _SubjectPageState extends State<SubjectPage>
    with SingleTickerProviderStateMixin {
  String _searchTerm = '';
  String _selectedSort = '';
  List<Map<String, dynamic>> _subjects = [];
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _isSearchFocused = false;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _searchFocusNode.addListener(() {
      setState(() {
        _isSearchFocused = _searchFocusNode.hasFocus;
      });
      if (_searchFocusNode.hasFocus) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    CollectionReference notesCollection =
        FirebaseFirestore.instance.collection('notes');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        bottom: OfflineBanner(),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  widget.departmentName,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    overflow: TextOverflow.ellipsis,
                    fontSize: 18,
                    fontFamily: 'Poppins',
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CartPage()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    const Icon(Icons.shopping_cart, color: Colors.black),
                    ValueListenableBuilder<int>(
                      valueListenable: cartNotifier,
                      builder: (context, cartCount, child) {
                        return cartCount > 0
                            ? Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.red,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      spreadRadius: 1,
                                      blurRadius: 2,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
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
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () {
            Get.offAll(() => HomeScreen());
          },
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Colors.grey.shade50,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Search Bar and Filter
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _isSearchFocused
                          ? Colors.blue.withOpacity(0.15)
                          : Colors.grey.withOpacity(0.1),
                      blurRadius: 8,
                      spreadRadius: 2,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isSearchFocused
                                ? Colors.blue.shade300
                                : Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          style: const TextStyle(fontFamily: 'Poppins'),
                          decoration: InputDecoration(
                            prefixIcon: AnimatedBuilder(
                              animation: _animation,
                              builder: (context, child) {
                                return Icon(
                                  Icons.search,
                                  color: _isSearchFocused
                                      ? Colors.blue
                                      : Colors.grey.shade600,
                                  size: 20,
                                );
                              },
                            ),
                            border: InputBorder.none,
                            hintText: 'Search Subjects...',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade400,
                              fontFamily: 'Poppins',
                              fontSize: 14,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchTerm = value.toLowerCase();
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 4,
                            spreadRadius: 1,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: PopupMenuButton<String>(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        icon: Icon(
                          Icons.filter_list,
                          color: _selectedSort.isNotEmpty
                              ? Colors.blue
                              : Colors.grey.shade600,
                        ),
                        onSelected: (value) {
                          setState(() {
                            _selectedSort = value;
                            _subjects.sort((a, b) {
                              double priceA =
                                  double.tryParse(a['price'].toString()) ?? 0;
                              double priceB =
                                  double.tryParse(b['price'].toString()) ?? 0;
                              return _selectedSort == 'Low to High'
                                  ? priceA.compareTo(priceB)
                                  : priceB.compareTo(priceA);
                            });
                          });
                        },
                        offset: const Offset(0, 40),
                        elevation: 8,
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'Low to High',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.arrow_upward,
                                  size: 16,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Price: Low to High',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    color: _selectedSort == 'Low to High'
                                        ? Colors.blue
                                        : Colors.black87,
                                    fontWeight: _selectedSort == 'Low to High'
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                const Spacer(),
                                if (_selectedSort == 'Low to High')
                                  const Icon(Icons.check,
                                      color: Colors.blue, size: 18),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'High to Low',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.arrow_downward,
                                  size: 16,
                                  color: Colors.red,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Price: High to Low',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    color: _selectedSort == 'High to Low'
                                        ? Colors.blue
                                        : Colors.black87,
                                    fontWeight: _selectedSort == 'High to Low'
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                const Spacer(),
                                if (_selectedSort == 'High to Low')
                                  const Icon(Icons.check,
                                      color: Colors.blue, size: 18),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Filter Tags
              if (_selectedSort.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 6.0,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Price: $_selectedSort',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.blue,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedSort = '';
                                });
                              },
                              child: const Icon(
                                Icons.close,
                                size: 14,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // Subject List
              Expanded(
                child: FutureBuilder<QuerySnapshot>(
                  future: notesCollection
                      .where('department', isEqualTo: widget.departmentName)
                      .get(),
                  builder: (context, departmentSnapshot) {
                    if (departmentSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return _buildShimmerList();
                    }

                    if (departmentSnapshot.hasError) {
                      return _buildErrorWidget(departmentSnapshot.error);
                    }

                    if (!departmentSnapshot.hasData ||
                        departmentSnapshot.data!.docs.isEmpty) {
                      return _buildEmptyWidget('Department not found.');
                    }

                    var departmentDoc = departmentSnapshot.data!.docs.first;
                    CollectionReference subjectsRef = notesCollection
                        .doc(departmentDoc.id)
                        .collection('subjects');

                    return FutureBuilder<QuerySnapshot>(
                      future: subjectsRef.get(),
                      builder: (context, subjectsSnapshot) {
                        if (subjectsSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return _buildShimmerList();
                        }

                        if (subjectsSnapshot.hasError) {
                          return _buildErrorWidget(subjectsSnapshot.error);
                        }

                        if (!subjectsSnapshot.hasData ||
                            subjectsSnapshot.data!.docs.isEmpty) {
                          return _buildEmptyWidget(
                              'No subjects found for this department.');
                        }

                        _subjects = subjectsSnapshot.data!.docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return {
                            'name': data['subject'] ?? 'Unknown Subject',
                            'professorName': data['name'] ?? 'Team Asmolg',
                            'price': data['price'] ?? 'Free',
                            'subjectId': doc.id,
                          };
                        }).where((subject) {
                          return subject['name']!
                              .toLowerCase()
                              .contains(_searchTerm);
                        }).toList();

                        // Check subscription status
                        return FutureBuilder<DocumentSnapshot>(
                          future: FirebaseFirestore.instance
                              .collection('users')
                              .doc(FirebaseAuth.instance.currentUser?.email)
                              .get(),
                          builder: (context, userSnapshot) {
                            if (userSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return _buildShimmerList();
                            }

                            if (userSnapshot.hasError) {
                              return _buildErrorWidget(userSnapshot.error);
                            }

                            List<dynamic> subscribedSubjects = [];

                            if (userSnapshot.hasData &&
                                userSnapshot.data != null &&
                                userSnapshot.data!.exists) {
                              // Safe access to bought_content field
                              Map<String, dynamic> userData = userSnapshot.data!
                                  .data() as Map<String, dynamic>;

                              if (userData.containsKey('bought_content')) {
                                subscribedSubjects =
                                    userData['bought_content'] ?? [];
                              }
                            }

                            // Sort the subjects
                            _subjects.sort((a, b) {
                              bool isSubscribedA = subscribedSubjects.any(
                                  (content) =>
                                      content['subject_id'] == a['subjectId']);
                              bool isSubscribedB = subscribedSubjects.any(
                                  (content) =>
                                      content['subject_id'] == b['subjectId']);

                              // Subscribed subjects come first
                              if (isSubscribedA && !isSubscribedB) return -1;
                              if (!isSubscribedA && isSubscribedB) return 1;

                              // Apply price sorting if applicable
                              if (_selectedSort.isNotEmpty) {
                                double priceA =
                                    double.tryParse(a['price'].toString()) ?? 0;
                                double priceB =
                                    double.tryParse(b['price'].toString()) ?? 0;
                                return _selectedSort == 'Low to High'
                                    ? priceA.compareTo(priceB)
                                    : priceB.compareTo(priceA);
                              }

                              return 0; // Otherwise, maintain original order
                            });

                            if (_subjects.isEmpty) {
                              return _buildEmptyWidget(
                                  'No subjects found for this department.');
                            }

                            return AnimatedList(
                              initialItemCount: _subjects.length,
                              itemBuilder: (context, index, animation) {
                                final subject = _subjects[index];

                                // Check if this subject is already subscribed
                                bool isSubscribed = subscribedSubjects.any(
                                    (content) =>
                                        content['subject_id'] ==
                                        subject['subjectId']);

                                return SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(1, 0),
                                    end: Offset.zero,
                                  ).animate(CurvedAnimation(
                                    parent: animation,
                                    curve: Curves.easeOut,
                                  )),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12.0),
                                      child: ModernSubjectCard(
                                        subjectName: subject['name']!,
                                        professorName:
                                            subject['professorName']!,
                                        price: subject['price']!,
                                        departmentId: widget.departmentName,
                                        subjectId: subject['subjectId']!,
                                        isSubscribed: isSubscribed,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Modern Error Widget
  Widget _buildErrorWidget(dynamic error) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red.shade800,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Error: ${error.toString()}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.red.shade700,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {});
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  // Modern Empty Widget
  Widget _buildEmptyWidget(String message) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              color: Colors.grey.shade500,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
                fontFamily: 'Poppins',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Shimmer Placeholder
Widget _buildShimmerList() {
  return ListView.builder(
    itemCount: 6,
    itemBuilder: (context, index) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 20,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 16,
                    width: 150,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        height: 18,
                        width: 80,
                        color: Colors.white,
                      ),
                      Container(
                        height: 24,
                        width: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class ModernSubjectCard extends StatefulWidget {
  final String subjectName;
  final String professorName;
  final String price;
  final String departmentId;
  final String subjectId;
  final bool isSubscribed;

  const ModernSubjectCard({
    Key? key,
    required this.subjectName,
    required this.professorName,
    required this.price,
    required this.departmentId,
    required this.subjectId,
    this.isSubscribed = false,
  }) : super(key: key);

  @override
  _ModernSubjectCardState createState() => _ModernSubjectCardState();
}

class _ModernSubjectCardState extends State<ModernSubjectCard>
    with SingleTickerProviderStateMixin {
  late Razorpay razorpay;
  String? _offerPrice;
  String? _offerTagline;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    AwesomeNotifications().setListeners(
        onActionReceivedMethod: NotificationController.onActionReceivedMethod,
        onNotificationCreatedMethod:
            NotificationController.onNotificationCreatedMethod,
        onNotificationDisplayedMethod:
            NotificationController.onNotificationDisplayedMethod,
        onDismissActionReceivedMethod:
            NotificationController.onDismissActionReceivedMethod);

    razorpay = Razorpay();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentError);
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWallet);
  }

  void handlePaymentSuccess(PaymentSuccessResponse response) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      String userEmail = user.email ?? '';
      String mobileNo = await _getUserMobileNumber(userEmail);

      String priceToStore = _offerPrice ?? widget.price;

      await FirebaseFirestore.instance.collection('users').doc(userEmail).set({
        'bought_content': FieldValue.arrayUnion([
          {
            'subject_name': widget.subjectName,
            'subject_id': widget.subjectId,
            'price': priceToStore,
            'department_name': widget.departmentId,
            'date': DateTime.now().toIso8601String(),
            'mobile_no': mobileNo,
            'payment_id': response.paymentId,
          }
        ]),
      }, SetOptions(merge: true));

      // Remove from cart after successful purchase
      cartNotifier.removeItemById(widget.subjectId);

      // Show success snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              const Text(
                'Payment Successful!',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          margin: const EdgeInsets.all(8),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => NotesPage(
            departmentDocId: widget.departmentId,
            subjectDocId: widget.subjectId,
            subjectName: widget.subjectName,
          ),
        ),
      );
    }
  }

  void handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Payment Failed: ${response.message}',
                style: const TextStyle(fontFamily: 'Poppins'),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(8),
      ),
    );
  }

  void handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.account_balance_wallet, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              'External Wallet Used: ${response.walletName}',
              style: const TextStyle(fontFamily: 'Poppins'),
            ),
          ],
        ),
        backgroundColor: Colors.blue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(8),
      ),
    );
  }

  Future<String> _getUserMobileNumber(String email) async {
    DocumentSnapshot userDoc =
        await FirebaseFirestore.instance.collection('users').doc(email).get();

    if (userDoc.exists) {
      Map<String, dynamic>? userData = userDoc.data() as Map<String, dynamic>?;
      if (userData != null && userData.containsKey('MobileNumber')) {
        return userData['MobileNumber'] ?? '0000000000';
      }
    }
    return '0000000000';
  }

  void handleCardTap(bool isSubscribed, bool isInCart) {
    if (isSubscribed) {
      // If already subscribed, go to notes page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NotesPage(
            departmentDocId: widget.departmentId,
            subjectDocId: widget.subjectId,
            subjectName: widget.subjectName,
          ),
        ),
      );
    } else {
      // Show content preview before adding to cart
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ContentPreviewPage(
            departmentName: widget.departmentId,
            subjectName: widget.subjectName,
            subjectId: widget.subjectId,
            price: _offerPrice ?? widget.price,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    razorpay.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Stream for offer price
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Miscellaneous')
          .doc('offer 1')
          .snapshots(),
      builder: (context, offerSnapshot) {
        if (offerSnapshot.hasData && offerSnapshot.data!.exists) {
          var data = offerSnapshot.data!.data() as Map<String, dynamic>;
          _offerPrice = data['price']?.toString();
          _offerTagline = data['tagline']?.toString();
        } else {
          _offerPrice = null;
          _offerTagline = null;
        }

        // Use ValueListenableBuilder to listen to cart changes in real-time
        return ValueListenableBuilder<int>(
          valueListenable: cartNotifier,
          builder: (context, cartCount, child) {
            // Check if this subject is in cart
            bool isInCart = cartNotifier.isAdded(widget.subjectId);

            return GestureDetector(
              onTap: () => handleCardTap(widget.isSubscribed, isInCart),
              onTapDown: (_) => _controller.forward(),
              onTapUp: (_) => _controller.reverse(),
              onTapCancel: () => _controller.reverse(),
              child: AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 8,
                        spreadRadius: 1,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    border: Border.all(
                      color: widget.isSubscribed
                          ? Colors.green.withOpacity(0.3)
                          : isInCart
                              ? Colors.blue.withOpacity(0.3)
                              : Colors.grey.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Subject Name
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const FaIcon(
                                    FontAwesomeIcons.bookOpen,
                                    color: Colors.blue,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.subjectName,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black87,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      // Professor Name
                                      Row(
                                        children: [
                                          const FaIcon(
                                            FontAwesomeIcons.userTie,
                                            color: Colors.grey,
                                            size: 12,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              widget.professorName,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.grey.shade600,
                                                fontFamily: 'Poppins',
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Price Row (only show if not subscribed)
                            if (!widget.isSubscribed)
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      if (_offerPrice != null)
                                        Row(
                                          children: [
                                            Text(
                                              "₹${widget.price}",
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.grey.shade500,
                                                decoration:
                                                    TextDecoration.lineThrough,
                                                fontFamily: 'Poppins',
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (_offerPrice != null)
                                        const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.green.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                            color:
                                                Colors.green.withOpacity(0.3),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const FaIcon(
                                              FontAwesomeIcons.indianRupeeSign,
                                              color: Colors.green,
                                              size: 12,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              _offerPrice != null
                                                  ? "${_offerPrice}"
                                                  : "${widget.price}",
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green,
                                                fontFamily: 'Poppins',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (!isInCart)
                                    Container(
                                      decoration: BoxDecoration(
                                        color: widget.isSubscribed
                                            ? Colors.green
                                            : Colors.blue,
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                            color: widget.isSubscribed
                                                ? Colors.green.withOpacity(0.3)
                                                : Colors.blue.withOpacity(0.3),
                                            blurRadius: 4,
                                            spreadRadius: 1,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            widget.isSubscribed
                                                ? Icons.check
                                                : Icons.preview,
                                            color: Colors.white,
                                            size: 14,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            widget.isSubscribed
                                                ? "View"
                                                : "Preview",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (isInCart)
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.orange,
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.orange.withOpacity(0.3),
                                            blurRadius: 4,
                                            spreadRadius: 1,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.shopping_cart_checkout,
                                            color: Colors.white,
                                            size: 14,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            "In Cart",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            // For subscribed subjects, show access button
                            if (widget.isSubscribed)
                              Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.green.withOpacity(0.3),
                                        blurRadius: 4,
                                        spreadRadius: 1,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.access_time_filled,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        "Access Notes",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Special offer tag
                      if (_offerTagline != null &&
                          !widget.isSubscribed &&
                          !isInCart)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.orange.withOpacity(0.3),
                                  blurRadius: 4,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const FaIcon(
                                  FontAwesomeIcons.tags,
                                  color: Colors.white,
                                  size: 10,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _offerTagline!,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      // Subscribed badge
                      if (widget.isSubscribed)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.3),
                                  blurRadius: 4,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.white,
                                  size: 10,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "Subscribed",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      // In cart badge
                      if (isInCart && !widget.isSubscribed)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.3),
                                  blurRadius: 4,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.shopping_cart,
                                  color: Colors.white,
                                  size: 10,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "In Cart",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
