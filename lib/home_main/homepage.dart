import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:worker_station/auth/login.dart';
import 'package:worker_station/home_main/AllCategoriesPage.dart';
import 'package:worker_station/home_main/Workerliste.dart';
import 'package:worker_station/status/ContactUsPage.dart';
import 'package:worker_station/status/setting.dart';
import 'package:worker_station/status/user_info_page.dart';
import 'package:worker_station/status/notifications_page.dart';
import 'package:worker_station/status/wallet_page.dart';
import 'package:worker_station/status/Urgent Help.dart';

class Homepage extends StatefulWidget {
  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final PageController _bannerController = PageController();
  int _currentPage = 0;
  Timer? _bannerTimer;

  final List<Map<String, String>> banners = [
    {'title': 'Need Help Fast?', 'desc': 'Request a worker in minutes'},
    {'title': 'Verified Workers', 'desc': 'All workers are background-checked'},
    {'title': 'Track Your Request', 'desc': 'Get live updates on your job'},
    {'title': 'Special Deals', 'desc': '10% off for new users this month'},
    {'title': 'Easy Payment', 'desc': 'Pay securely in-app'},
    {'title': 'Chat with Worker', 'desc': 'Contact directly through the app'},
    {'title': '24/7 Support', 'desc': 'We’re here for you anytime'},
  ];

  final List<Map<String, dynamic>> categories = [
    {'icon': Icons.cleaning_services, 'label': 'Cleaning'},
    {'icon': Icons.format_paint, 'label': 'Painting'},
    {'icon': Icons.plumbing, 'label': 'Plumber'},
    {'icon': Icons.grass, 'label': 'Gardener'},
  ];
final List<Map<String, String>> offers = [
  {
    'title': 'Fix kitchen sink',
    'desc': 'Reliable plumber nearby',
    'category': 'plumber'
  },
  {
    'title': 'Paint living room',
    'desc': 'Top rated painter available',
    'category': 'painting'
  },
  {
    'title': 'Garden cleanup',
    'desc': 'Available this week',
    'category': 'gardener'
  },
];
  @override
  void initState() {
    super.initState();
    _startAutoBanner();
  }

  void _startAutoBanner() {
    _bannerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (_currentPage < banners.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _bannerController.animateToPage(
        _currentPage,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text('Worker Station',
            style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications, color: Colors.blue.shade900),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => NotificationsPage()));
            },
          )
        ],
        iconTheme: IconThemeData(color: Colors.blue.shade900),
      ),
  
      
drawer: Drawer(
  child: ListView(
    children: [
      DrawerHeader(
        decoration: BoxDecoration(color: Colors.blue.shade900),
        child: FutureBuilder<User?>(
          future: Future.value(FirebaseAuth.instance.currentUser),
          builder: (context, snapshot) {
            final user = snapshot.data;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundImage: user?.photoURL != null
                      ? NetworkImage(user!.photoURL!)
                      : AssetImage("images/logo.png") as ImageProvider,
                  child: user?.photoURL == null ? Icon(Icons.person, size: 28, color: Colors.white) : null,
                ),
                SizedBox(height: 10),
                Text(
                  user?.displayName ?? 'Guest User',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  user?.email ?? '',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            );
          },
        ),
      ),
      _buildDrawerItem(context, Icons.account_circle, 'My Account', UserInfoPage()),
      _buildDrawerItem(context, Icons.warning_amber_rounded, 'Urgent Help', EmergencyBookingPage()),
      _buildDrawerItem(context, Icons.wallet, 'Wallet', WalletPage()),
      _buildDrawerItem(context, Icons.settings, 'Settings', SettingsPage()),
      _buildDrawerItem(context, Icons.phone, 'Contact Us', ContactUsPage()),
      _buildDrawerItem(context, Icons.exit_to_app_rounded, 'Log out', login()),
    ],
  ),
),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          SizedBox(height: 20),
          _buildBannerSlider(),


SizedBox(height: 30),
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    _buildSectionTitle('Categories'),
    TextButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AllCategoriesPage()),
        );
      },
      child: Text("Browse all", style: TextStyle(color: Colors.blue)),
    ),
  ],
),
SizedBox(
  height: 100,
  child: ListView.separated(
    scrollDirection: Axis.horizontal,
    itemCount: categories.length,
    separatorBuilder: (_, __) => SizedBox(width: 10),
    itemBuilder: (context, index) {
      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SelectClientPage(
                category: categories[index]['label'].toString().toLowerCase(),
              ),
            ),
          );
        },
        child: Container(
          width: 90,
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 4)],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(categories[index]['icon'], size: 32, color: Colors.blue.shade800),
              SizedBox(height: 6),
              Text(categories[index]['label'], style: TextStyle(fontSize: 13)),
            ],
          ),
        ),
      );
    },
  ),
),
      
          SizedBox(height: 30),
          _buildSectionTitle('Suggestions'),
...offers.map((offer) => _buildSuggestedCard(
  offer['title']!,
  offer['desc']!,
  offer['category']!,
)).toList(),          SizedBox(height: 30), 
            Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    _buildSectionTitle("How it works"),
    SizedBox(height: 10),
    _buildHowItWorksSection(context),
    SizedBox(height: 30),
  ],
),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, Widget page) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue.shade700),
      title: Text(title),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
    );
  }

  Widget _buildBannerSlider() {
    return SizedBox(
      height: 160,
      child: PageView.builder(
        controller: _bannerController,
        itemCount: banners.length,
        itemBuilder: (context, index) {
          return Container(
            margin: EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.blue.shade800,
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: AssetImage('images/banner.jpg'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.4),
                  BlendMode.darken,
                ),
              ),
            ),
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  banners[index]['title']!,
                  style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  banners[index]['desc']!,
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
Widget _buildModernCard({
  required BuildContext context,
  required IconData icon,
  required String title,
  required String description,
  required String buttonText,
  required VoidCallback onPressed,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.shade200.withOpacity(0.4),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, size: 40, color: Colors.blue.shade800),
          ),
          SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey.shade900,
            ),
          ),
          SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Colors.blueGrey.shade600,
              height: 1.4,
            ),
          ),
          Spacer(),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            ),
            child: Text(buttonText, style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    ),
  );
}


Widget _buildHowItWorksSection(BuildContext context) {
  return SizedBox(
    height: 320,
    child: PageView(
      controller: PageController(viewportFraction: 0.85),
      children: [
        _buildModernCard(
          context: context,
          icon: Icons.person_outline,
          title: 'Complete Your Profile',
          description: 'To request services and connect with workers, please complete your account information.',
          buttonText: 'Complete Now',
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UserInfoPage())),
        ),
        _buildModernCard(
          context: context,
          icon: Icons.info_outline,
          title: 'How It Works',
          description: 'Choose a category, find a worker, contact them, and get the job done!',
          buttonText: 'Got It',
          onPressed: () {},
        ),
        _buildModernCard(
          context: context,
          icon: Icons.payment_outlined,
          title: 'Add Payment Method',
          description: 'Add a payment method to easily and securely complete your requests.',
          buttonText: 'Add Now',
          onPressed: () {},
        ),
      ],
    ),
  );
}

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
    );
  }
Widget _buildSuggestedCard(String title, String subtitle, String category) {
  return Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    elevation: 2,
    margin: EdgeInsets.symmetric(vertical: 8),
    child: ListTile(
      leading: Icon(Icons.handyman, color: Colors.blue),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SelectClientPage(category: category.toLowerCase()),
          ),
        );
      },
    ),
  );
}
}