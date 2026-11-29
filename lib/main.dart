import 'package:flutter/material.dart';

// ───────────────────────── THEME COLORS ─────────────────────────
const Color kIndigo = Color(0xFF4F46E5);
const Color kTeal = Color(0xFF14B8A6);
const Color kNavy = Color(0xFF0F172A);
const Color kBg = Color(0xFFF5F7FB);

// Global theme switch (controlled from Settings screen)
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() => runApp(const MyApp());

// ───────────────────────── DATA MODEL ─────────────────────────
class Product {
  final String name;
  final String category;
  final double price;
  final double rating;
  final String description;
  final IconData icon;

  const Product({
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.description,
    required this.icon,
  });
}

const List<Product> products = [
  Product(
    name: 'Aero Headphones',
    category: 'Audio',
    price: 129.99,
    rating: 4.8,
    description:
        'Wireless noise-cancelling headphones with 40 hours of battery life and studio-grade sound.',
    icon: Icons.headphones_rounded,
  ),
  Product(
    name: 'Pulse Smartwatch',
    category: 'Wearables',
    price: 199.00,
    rating: 4.6,
    description:
        'Track your health, workouts and notifications with a bright AMOLED display and 7-day battery.',
    icon: Icons.watch_rounded,
  ),
  Product(
    name: 'Nova Laptop',
    category: 'Computers',
    price: 949.50,
    rating: 4.9,
    description:
        'Ultra-light 14" laptop with a fast processor, 16GB RAM and all-day battery for professionals.',
    icon: Icons.laptop_mac_rounded,
  ),
  Product(
    name: 'Snap Camera',
    category: 'Photography',
    price: 549.00,
    rating: 4.7,
    description:
        'Mirrorless camera with 4K video, fast autofocus and a compact body perfect for creators.',
    icon: Icons.photo_camera_rounded,
  ),
  Product(
    name: 'Echo Speaker',
    category: 'Audio',
    price: 79.99,
    rating: 4.4,
    description:
        'Portable Bluetooth speaker with deep bass, waterproof design and 12-hour playtime.',
    icon: Icons.speaker_rounded,
  ),
  Product(
    name: 'Vision Tablet',
    category: 'Computers',
    price: 399.00,
    rating: 4.5,
    description:
        'Crisp 11" tablet with stylus support, ideal for notes, drawing and entertainment.',
    icon: Icons.tablet_mac_rounded,
  ),
];

// ───────────────────────── APP ROOT ─────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  ThemeData _buildTheme(Brightness brightness) {
    final bool dark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: kIndigo,
        secondary: kTeal,
        brightness: brightness,
      ),
      scaffoldBackgroundColor: dark ? kNavy : kBg,
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? kNavy : kBg,
        foregroundColor: dark ? Colors.white : kNavy,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: dark ? Colors.white : kNavy,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: kIndigo,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Multi-Screen App',
          debugShowCheckedModeBanner: false,
          theme: _buildTheme(Brightness.light),
          darkTheme: _buildTheme(Brightness.dark),
          themeMode: mode,

          // NAMED ROUTES
          initialRoute: '/',
          routes: {
            '/': (context) => const MainShell(),
            '/settings': (context) => const SettingsScreen(),
            '/details': (context) {
              // Receiving data through route arguments
              final product =
                  ModalRoute.of(context)!.settings.arguments as Product;
              return DetailsScreen(product: product);
            },
          },
        );
      },
    );
  }
}

// ───────────────────────── MAIN SHELL (BottomNavigationBar) ─────────────────────────
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    ProfileScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          selectedItemColor: kIndigo,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1E293B)
              : Colors.white,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── HOME SCREEN ─────────────────────────
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Navigator.push + waiting for a result from Navigator.pop
  Future<void> _openDetails(BuildContext context, Product product) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => DetailsScreen(product: product)),
    );

    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result),
          backgroundColor: kTeal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back 👋',
                              style: TextStyle(
                                color: dark ? Colors.white70 : Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Discover Products',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: dark ? Colors.white : kNavy,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: kIndigo,
                        child: const Icon(Icons.notifications_rounded,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),

              // Featured banner → uses NAMED ROUTE with arguments
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/details',
                      arguments: products[2],
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(
                          colors: [kIndigo, Color(0xFF7C3AED)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: kIndigo.withOpacity(0.35),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: kTeal,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'FEATURED',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'Nova Laptop',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Power meets portability.\nTap to view details',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.laptop_mac_rounded,
                              size: 90, color: Colors.white24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Section title
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Text(
                    'Popular Products',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: dark ? Colors.white : kNavy,
                    ),
                  ),
                ),
              ),

              // Product grid → Navigator.push with constructor data
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.82,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => ProductCard(
                      product: products[i],
                      onTap: () => _openDetails(context, products[i]),
                    ),
                    childCount: products.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(dark ? 0.3 : 0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Hero(
                tag: product.name,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                    gradient: LinearGradient(
                      colors: [
                        kIndigo.withOpacity(0.12),
                        kTeal.withOpacity(0.18),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(product.icon, size: 64, color: kIndigo),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category,
                    style: const TextStyle(
                        color: kTeal,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: dark ? Colors.white : kNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: kIndigo,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 16, color: Color(0xFFFBBF24)),
                          const SizedBox(width: 2),
                          Text('${product.rating}',
                              style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── DETAILS SCREEN ─────────────────────────
class DetailsScreen extends StatefulWidget {
  final Product product; // data passed from the previous screen

  const DetailsScreen({super.key, required this.product});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final double total = p.price * _qty;

    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Hero(
                tag: p.name,
                child: Container(
                  height: 240,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      colors: [kIndigo, kTeal],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(p.icon, size: 110, color: Colors.white),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: kTeal.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      p.category,
                      style: const TextStyle(
                          color: kTeal, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Color(0xFFFBBF24)),
                      const SizedBox(width: 4),
                      Text(
                        '${p.rating}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                p.name,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: dark ? Colors.white : kNavy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '\$${p.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: kIndigo,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                p.description,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  color: dark ? Colors.white70 : Colors.grey[700],
                ),
              ),
              const SizedBox(height: 24),

              // Quantity selector
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Quantity',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed:
                              _qty > 1 ? () => setState(() => _qty--) : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text('$_qty',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700)),
                        ),
                        IconButton.filled(
                          style: IconButton.styleFrom(backgroundColor: kIndigo),
                          onPressed: () => setState(() => _qty++),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Add to cart → Navigator.pop returning data to Home
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(
                    context,
                    '$_qty × ${p.name} added to cart (\$${total.toStringAsFixed(2)})',
                  );
                },
                icon: const Icon(Icons.shopping_bag_rounded),
                label: Text('Add to Cart  •  \$${total.toStringAsFixed(2)}'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(context), // simple pop
                style: OutlinedButton.styleFrom(
                  foregroundColor: kIndigo,
                  side: const BorderSide(color: kIndigo),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── PROFILE SCREEN ─────────────────────────
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    Widget stat(String value, String label) => Expanded(
          child: Column(
            children: [
              Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(color: Colors.white70)),
            ],
          ),
        );

    Widget tile(IconData icon, String title, VoidCallback onTap) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            onTap: onTap,
            leading: CircleAvatar(
              backgroundColor: kIndigo.withOpacity(0.12),
              child: Icon(icon, color: kIndigo),
            ),
            title: Text(title,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        );

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    colors: [kIndigo, Color(0xFF7C3AED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 46,
                      backgroundColor: kTeal,
                      child: Icon(Icons.person_rounded,
                          size: 56, color: Colors.white),
                    ),
                    const SizedBox(height: 14),
                    const Text('Ayesha Khan',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    const Text('ayesha.khan@example.com',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        stat('12', 'Orders'),
                        stat('5', 'Wishlist'),
                        stat('4.9', 'Rating'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              tile(Icons.shopping_bag_rounded, 'My Orders', () {}),
              tile(Icons.favorite_rounded, 'Wishlist', () {}),
              // Named route navigation
              tile(Icons.settings_rounded, 'Open Settings (named route)', () {
                Navigator.pushNamed(context, '/settings');
              }),
              tile(Icons.logout_rounded, 'Logout', () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logged out (demo)')),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── SETTINGS SCREEN ─────────────────────────
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _emailUpdates = false;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    Widget card(List<Widget> children) => Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(children: children),
        );

    return Scaffold(
      // Back button appears automatically when opened via pushNamed
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 10),
                child: Text('APPEARANCE',
                    style: TextStyle(
                        color: kTeal,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1)),
              ),
              card([
                SwitchListTile(
                  activeColor: kTeal,
                  secondary: const Icon(Icons.dark_mode_rounded, color: kIndigo),
                  title: const Text('Dark Mode'),
                  value: themeNotifier.value == ThemeMode.dark,
                  onChanged: (v) {
                    themeNotifier.value = v ? ThemeMode.dark : ThemeMode.light;
                  },
                ),
              ]),
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 10),
                child: Text('NOTIFICATIONS',
                    style: TextStyle(
                        color: kTeal,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1)),
              ),
              card([
                SwitchListTile(
                  activeColor: kTeal,
                  secondary:
                      const Icon(Icons.notifications_rounded, color: kIndigo),
                  title: const Text('Push Notifications'),
                  value: _notifications,
                  onChanged: (v) => setState(() => _notifications = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  activeColor: kTeal,
                  secondary: const Icon(Icons.email_rounded, color: kIndigo),
                  title: const Text('Email Updates'),
                  value: _emailUpdates,
                  onChanged: (v) => setState(() => _emailUpdates = v),
                ),
              ]),
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 10),
                child: Text('ABOUT',
                    style: TextStyle(
                        color: kTeal,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1)),
              ),
              card([
                ListTile(
                  leading: const Icon(Icons.info_rounded, color: kIndigo),
                  title: const Text('About this app'),
                  subtitle: const Text('Version 1.0.0'),
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'Multi-Screen App',
                    applicationVersion: '1.0.0',
                    children: const [
                      Text('Week 5 — Navigation & Multiple Screens in Flutter.'),
                    ],
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}