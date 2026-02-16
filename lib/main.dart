import 'package:flutter/material.dart';

// --- Models ---
class Product {
  final String id;
  final String name;
  final String imageUrl;
  final bool isAsset; // Add this line
  final double basePrice;
  final List<Color> colors;
  final List<String> sizes;

  const Product({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.isAsset = false, // Add this line
    required this.basePrice,
    required this.colors,
    required this.sizes,
  });
}

class CartItem {
  final Product product;
  final Color color;
  final String size;
  final int quantity;
  final double unitPrice;

  CartItem({
    required this.product,
    required this.color,
    required this.size,
    required this.quantity,
    required this.unitPrice,
  });

  double get total => unitPrice * quantity;
}

// --- Simple app-wide state (no external packages) ---
class AppState extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get count => _items.fold(0, (a, b) => a + b.quantity);
  double get total => _items.fold(0.0, (a, b) => a + b.total);

  void add(CartItem item) {
    // Merge same (product+color+size) lines
    final i = _items.indexWhere((e) =>
    e.product.id == item.product.id &&
        e.color.value == item.color.value &&
        e.size == item.size);
    if (i >= 0) {
      final existing = _items[i];
      _items[i] = CartItem(
        product: existing.product,
         color: existing.color,
        size: existing.size,
        quantity: existing.quantity + item.quantity,
        unitPrice: existing.unitPrice,
      );
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void removeAt(int index) {
    _items.removeAt(index);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

void main() {
  runApp(StateProvider(state: AppState(), child: MyApp()));
}

// --- InheritedNotifier to expose AppState without packages ---
class StateProvider extends InheritedNotifier<AppState> {
  const StateProvider({super.key, required super.child, required AppState state})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StateProvider>()!.notifier!;
}

// --- Sample catalog (network images so no assets needed) ---
final catalog = <Product>[
  Product(
    id: 'p1',
    name: 'White & Blue Bag',
    imageUrl: 'assets/images/white_blue.jpg',
    isAsset: true,
    basePrice: 20.0,
    colors: [Colors.black, Colors.white, Colors.red, Colors.blue, Colors.green],
    sizes: ['M', 'L'],
  ),
  Product(
    id: 'p2',
    name: 'White & Orange Bag',
    imageUrl: 'assets/images/white_orange.jpg',
    isAsset: true,
    basePrice: 20.0,
    colors: [Colors.grey, Colors.black, Colors.blue, Colors.purple],
    sizes: ['M', 'L'],
  ),
  Product(
    id: 'p3',
    name: 'Orange & Black Lining Bag',
    imageUrl: 'assets/images/orange_blacklining.jpg',
    isAsset: true,
    basePrice: 20.0,
    colors: [Colors.brown, Colors.black, Colors.white],
    sizes: ['Std'],
  ),
  Product(
    id: 'p4',
    name: 'Blue & White Lining Bag',
    imageUrl: 'assets/images/blue_whitelining.jpg',
    isAsset: true,
    basePrice: 20.0,
    colors: [Colors.brown, Colors.black, Colors.white],
    sizes: ['Std'],
  ),
  Product(
    id: 'p5',
    name: 'Green & Red Handle Bag',
    imageUrl: 'assets/images/green_red_bag.jpg',
    isAsset: true,
    basePrice: 20.0,
    colors: [Colors.brown, Colors.black, Colors.white],
    sizes: ['Std'],
  ),
  Product(
    id: 'p6',
    name: 'Black & White Handle Bag',
    imageUrl: 'assets/images/black_white_bag.jpg',
    isAsset: true,
    basePrice: 20.0,
    colors: [Colors.brown, Colors.black, Colors.white],
    sizes: ['Std'],
  ),
];

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return MaterialApp(
          title: 'Custom Shop',
          theme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            useMaterial3: true,
          ),
          home: ProductListScreen(),
        );
      },
    );
  }
}

// --- Screens ---

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Custom Shop'),
        actions: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CartScreen()),
                  );
                },
              ),
              Positioned(
                right: 8,
                top: 8,
                child: AnimatedBuilder(
                  animation: state,
                  builder: (_, __) => state.count == 0
                      ? const SizedBox.shrink()
                      : CircleAvatar(
                    radius: 10,
                    child: Text(
                      state.count.toString(),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .73),
        itemCount: catalog.length,
        itemBuilder: (_, i) => ProductCard(product: catalog[i]),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 2,
        child: Column(
          children: [
            Expanded(
              child: product.isAsset
                  ? Image.asset(product.imageUrl, fit: BoxFit.cover, width: double.infinity,)
                  : Image.network(product.imageUrl, fit: BoxFit.cover, width: double.infinity,),
            ),
            ListTile(
              dense: true,
              title: Text(product.name),
              subtitle: Text('\$${product.basePrice.toStringAsFixed(2)}'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Color selectedColor;
  late String selectedSize;
  int qty = 1;

  @override
  void initState() {
    super.initState();
    selectedColor = widget.product.colors.first;
    selectedSize = widget.product.sizes.first;
  }

  double get price {
    // Example pricing rule: +$2 for XL, +$1 for L
    double p = widget.product.basePrice;
    if (selectedSize == 'XL') p += 2;
    if (selectedSize == 'L') p += 1;
    return p;
  }

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.product.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 1.4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  widget.product.isAsset
                      ? Image.asset(widget.product.imageUrl, fit: BoxFit.cover)
                      : Image.network(widget.product.imageUrl, fit: BoxFit.cover),
                  // Color overlay preview (simulating color customization)
                  Container(color: selectedColor.withOpacity(0.25)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(widget.product.name,
              style: Theme.of(context).textTheme.headlineSmall),
          Text('Base: \$${widget.product.basePrice.toStringAsFixed(2)}'),
          const SizedBox(height: 16),

          // Color picker
          Text('Choose Color', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: widget.product.colors
                .map((c) => GestureDetector(
              onTap: () => setState(() => selectedColor = c),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: c.value == selectedColor.value
                        ? Colors.black
                        : Colors.grey.shade300,
                    width: c.value == selectedColor.value ? 2 : 1,
                  ),
                ),
              ),
            ))
                .toList(),
          ),
          const SizedBox(height: 16),

          // Size picker
          Text('Choose Size', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: widget.product.sizes
                .map(
                  (s) => ChoiceChip(
                label: Text(s),
                selected: selectedSize == s,
                onSelected: (_) => setState(() => selectedSize = s),
              ),
            )
                .toList(),
          ),
          const SizedBox(height: 16),

          // Quantity + Price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                IconButton(
                  onPressed: qty > 1 ? () => setState(() => qty--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(qty.toString()),
                IconButton(
                  onPressed: () => setState(() => qty++),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ]),
              Text('Unit: \$${price.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 8),
          Text('Line Total: \$${(price * qty).toStringAsFixed(2)}'),

          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.add_shopping_cart_outlined),
            label: const Text('Add to Cart'),
            onPressed: () {
              state.add(CartItem(
                product: widget.product,
                color: selectedColor,
                size: selectedSize,
                quantity: qty,
                unitPrice: price,
              ));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Added to cart')),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.shopping_cart_checkout_outlined),
        label: const Text('Go to Cart'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CartScreen()),
          );
        },
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Your Cart')),
      body: AnimatedBuilder(
        animation: state,
        builder: (_, __) {
          if (state.items.isEmpty) {
            return const Center(child: Text('Your cart is empty.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            separatorBuilder: (_, __) => const Divider(),
            itemCount: state.items.length,
            itemBuilder: (_, i) {
              final it = state.items[i];
              return ListTile(
                leading: CircleAvatar(backgroundColor: it.color),
                title: Text('${it.product.name} • ${it.size}'),
                subtitle: Text(
                    '${it.quantity} × \$${it.unitPrice.toStringAsFixed(2)}'),
                trailing: Text('\$${it.total.toStringAsFixed(2)}'),
                onLongPress: () => state.removeAt(i),
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Builder(
              builder: (context) {
                final total = StateProvider.of(context).total;
                return Text('Total: \$${total.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge);
              },
            ),
            FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => InvoiceScreen()),
                );
              },
              child: const Text('Checkout'),
            ),
          ],
        ),
      ),
    );
  }
}

class InvoiceScreen extends StatelessWidget {
  const InvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);
    final items = state.items;
    final total = state.total;

    return Scaffold(
      appBar: AppBar(title: const Text('Invoice')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Invoice #${DateTime.now().millisecondsSinceEpoch}',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('Date: ${DateTime.now()}'),
          const Divider(height: 32),
          ...items.map((it) => ListTile(
            leading: CircleAvatar(backgroundColor: it.color),
            title: Text('${it.product.name} (${it.size})'),
            subtitle: Text(
                '${it.quantity} × \$${it.unitPrice.toStringAsFixed(2)}'),
            trailing: Text('\$${it.total.toStringAsFixed(2)}'),
          )),
          const Divider(height: 32),
          Align(
            alignment: Alignment.centerRight,
            child: Text('Total: \$${total.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.headlineSmall),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.send_outlined),
            label: const Text('Place Order'),
            onPressed: () async {
              // Simulated “order placed” + delivery date notification
              final readyDate = DateTime.now().add(const Duration(days: 5));
              // In a real app, send to backend & FCM here.

              await showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Order Placed 🎉'),
                  content: Text(
                    'Thanks for your order!\n\n'
                        'An admin has been notified.\n'
                        'Your expected delivery/ready date is:\n'
                        '${readyDate.toLocal()}',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );

              // Clear cart and return to home
              StateProvider.of(context).clear();
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
        ],
      ),
    );
  }
}

