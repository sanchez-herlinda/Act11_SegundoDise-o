import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// --- DATA MODEL ---
class MenuItem {
  final IconData icon;
  final String title;
  final String description;
  final String price;
  final bool isSpecial; // To differentiate between large and small blocks styling

  const MenuItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.price,
    this.isSpecial = false,
  });
}

class CartData extends ChangeNotifier {
  final List<MenuItem> _items;

  CartData() : _items = <MenuItem>[
    const MenuItem(
      icon: Icons.local_pizza,
      title: "Pizza Margherita",
      description: "Extra queso mozzarella y albahaca fresca.",
      price: "\$12.00",
      isSpecial: false,
    ),
    const MenuItem(
      icon: Icons.wine_bar,
      title: "Chianti",
      description: "Copa de vino tinto.",
      price: "\$45.00",
      isSpecial: true,
    ),
    const MenuItem(
      icon: Icons.icecream,
      title: "Limoncello",
      description: "Licor tradicional.",
      price: "\$10.00",
      isSpecial: true,
    ),
  ];

  List<MenuItem> get items => List<MenuItem>.unmodifiable(_items);

  void addItem(MenuItem item) {
    _items.add(item);
    notifyListeners();
  }

  void removeItem(MenuItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void addGenericItem() {
    _items.add(
      MenuItem(
        icon: Icons.ramen_dining,
        title: "New Dish #${_items.length + 1}",
        description: "A freshly added item.",
        price: "\$9.99",
        isSpecial: _items.length % 2 == 0,
      ),
    );
    notifyListeners();
  }
}

void main() {
  runApp(
    ChangeNotifierProvider<CartData>(
      create: (BuildContext context) => CartData(),
      builder: (BuildContext context, Widget? child) {
        return const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: CarritoPage(),
        );
      },
    ),
  );
}

// --- MAIN PAGE WIDGET ---
class CarritoPage extends StatelessWidget {
  const CarritoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const StaticBottomNav(),
      body: Column(
        children: <Widget>[
          // Header with buttons and the wave
          const Header(),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Consumer<CartData>(
                builder: (BuildContext context, CartData cartData, Widget? child) {
                  final List<MenuItem> largeItems = cartData.items.where((MenuItem item) => !item.isSpecial).toList();
                  final List<MenuItem> specialItems = cartData.items.where((MenuItem item) => item.isSpecial).toList();

                  return Column(
                    children: <Widget>[
                      const SizedBox(height: 20),
                      // Large item blocks
                      ...largeItems.map<Widget>((MenuItem item) =>
                          Padding(
                            padding: const EdgeInsets.only(bottom: 25.0),
                            child: LargeMenuItemBlock(menuItem: item),
                          )
                      ),

                      // Group special items in rows of two
                      if (specialItems.isNotEmpty)
                        Column(
                          children: List<Widget>.generate(
                            (specialItems.length / 2).ceil(),
                            (int rowIndex) {
                              final int startIndex = rowIndex * 2;
                              final List<Widget> rowChildren = <Widget>[];

                              // First item in the row
                              rowChildren.add(Expanded(
                                child: SmallMenuItemBlock(menuItem: specialItems[startIndex]),
                              ));

                              // Check if there's a second item for this row
                              if (startIndex + 1 < specialItems.length) {
                                rowChildren.add(const SizedBox(width: 20));
                                rowChildren.add(Expanded(
                                  child: SmallMenuItemBlock(menuItem: specialItems[startIndex + 1]),
                                ));
                              } else {
                                // If there's only one item in the row, add an empty Expanded to balance
                                rowChildren.add(const SizedBox(width: 20)); // Still need separator
                                rowChildren.add(const Expanded(child: SizedBox.shrink()));
                              }

                              return Padding(
                                padding: EdgeInsets.only(bottom: rowIndex < (specialItems.length / 2).ceil() - 1 ? 20 : 0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: rowChildren,
                                ),
                              );
                            },
                          ),
                        ),

                      const SizedBox(height: 40),

                      // Button to add items to cart
                      AddActionButton(
                        onPressed: () => cartData.addGenericItem(),
                      ),
                      const SizedBox(height: 20),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- CUSTOM WIDGETS ---

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        const HeaderWave(),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1B261A)),
                  onPressed: () { /* Handle back button press */ },
                ),
                const Text(
                  'Mi Carrito',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: Color(0xFF1B261A),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined, color: Color(0xFF1B261A)),
                  onPressed: () { /* Handle shopping cart icon press */ },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class HeaderWave extends StatelessWidget {
  const HeaderWave({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: WaveClipper(),
      child: Container(
        height: 180,
        width: double.infinity,
        color: const Color(0xFFFFFDD0),
      ),
    );
  }
}

class LargeMenuItemBlock extends StatelessWidget {
  final MenuItem menuItem;

  const LargeMenuItemBlock({
    required this.menuItem,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: <BoxShadow>[
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFFFDF5E6),
              shape: BoxShape.circle,
            ),
            child: Icon(menuItem.icon, size: 50, color: const Color(0xFFBC412B)),
          ),
          const SizedBox(height: 15),
          Text(
            menuItem.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          Text(
            menuItem.description,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Text(menuItem.price, style: const TextStyle(color: Color(0xFFBC412B), fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}

class SmallMenuItemBlock extends StatelessWidget {
  final MenuItem menuItem;

  const SmallMenuItemBlock({
    required this.menuItem,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1B261A),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(menuItem.icon, size: 30, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            menuItem.title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            menuItem.description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white60, fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(menuItem.price, style: const TextStyle(color: Color(0xFFF5F5DC), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class AddActionButton extends StatelessWidget {
  final VoidCallback onPressed;

  const AddActionButton({
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFBC412B),
          shape: BoxShape.circle,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFFBC412B).withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            )
          ],
        ),
        child: IconButton(
          icon: const Icon(Icons.add, color: Colors.white, size: 35),
          onPressed: onPressed,
        ),
      ),
    );
  }
}

class StaticBottomNav extends StatelessWidget {
  const StaticBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black.withOpacity(0.05), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          IconButton(icon: const Icon(Icons.home_filled, color: Colors.grey, size: 28), onPressed: () {
            // Handle home button press
          }),
          const VerticalDivider(color: Colors.black12, indent: 20, endIndent: 20, width: 1),
          IconButton(icon: const Icon(Icons.restaurant_menu, color: Color(0xFFBC412B), size: 28), onPressed: () {
            // Handle restaurant menu button press
          }),
        ],
      ),
    );
  }
}

// --- CLASE PARA LA ONDA (WAVE) ---
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 40);
    var firstStart = Offset(size.width / 4, size.height);
    var firstEnd = Offset(size.width / 2.25, size.height - 30);
    path.quadraticBezierTo(firstStart.dx, firstStart.dy, firstEnd.dx, firstEnd.dy);

    var secondStart = Offset(size.width - (size.width / 3.24), size.height - 80);
    var secondEnd = Offset(size.width, size.height - 20);
    path.quadraticBezierTo(secondStart.dx, secondStart.dy, secondEnd.dx, secondEnd.dy);

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}