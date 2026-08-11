import 'package:flutter/material.dart';

void main() {
  runApp(const PoojaSamagriApp());
}

class PoojaSamagriApp extends StatelessWidget {
  const PoojaSamagriApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dukaan Hisaab',
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// Models
class InventoryItem {
  String id;
  String name;
  double purchasePrice;
  double sellingPrice;
  int quantity;
  DateTime dateAdded;

  InventoryItem({
    required this.id,
    required this.name,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.quantity,
    required this.dateAdded,
  });
}

class SaleItem {
  String itemName;
  int quantity;
  double pricePerUnit;
  double purchasePricePerUnit;

  SaleItem({
    required this.itemName,
    required this.quantity,
    required this.pricePerUnit,
    required this.purchasePricePerUnit,
  });
}

class SaleRecord {
  String id;
  String customerName;
  List<SaleItem> items;
  double totalAmount;
  double totalProfit;
  DateTime date;

  SaleRecord({
    required this.id,
    required this.customerName,
    required this.items,
    required this.totalAmount,
    required this.totalProfit,
    required this.date,
  });
}

// Global state for simplicity in code
List<InventoryItem> globalInventory = [];
List<SaleRecord> globalSales = [];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  double get totalMonthlySales {
    DateTime now = DateTime.now();
    return globalSales
        .where((s) => s.date.month == now.month && s.date.year == now.year)
        .fold(0.0, (sum, item) => sum + item.totalAmount);
  }

  double get totalMonthlyProfit {
    DateTime now = DateTime.now();
    return globalSales
        .where((s) => s.date.month == now.month && s.date.year == now.year)
        .fold(0.0, (sum, item) => sum + item.totalProfit);
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      buildDashboard(),
      buildInventoryTab(),
      buildSalesTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dukaan Hisaab (Shri Ji Store)'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Hisaab/Report'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Stock/Maal'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Bikri (Sales)'),
        ],
      ),
    );
  }

  // Dashboard Page
  Widget buildDashboard() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: Colors.orange.shade100,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text('Is Mahine Ki Kul Bikri', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('₹${totalMonthlySales.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, color: Colors.deepOrange, fontWeight: FontWeight.bold)),
                  const Divider(),
                  const Text('Is Mahine Ka Kul Shuddh Fayda (Profit)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('₹${totalMonthlyProfit.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, color: Colors.green, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Haal Hi Ki Bikri:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Expanded(
            child: globalSales.isEmpty
                ? const Center(child: Text('Abhi koi bikri nahi hui hai.'))
                : ListView.builder(
                    itemCount: globalSales.length,
                    itemBuilder: (context, index) {
                      final sale = globalSales[globalSales.length - 1 - index];
                      return Card(
                        child: ListTile(
                          title: Text('Grahak: ${sale.customerName}'),
                          subtitle: Text('Items: ${sale.items.length} | Date: ${sale.date.day}/${sale.date.month}/${sale.date.year}'),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('₹${sale.totalAmount}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text('Fayda: ₹${sale.totalProfit}', style: const TextStyle(color: Colors.green, fontSize: 12)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // Inventory Page
  Widget buildInventoryTab() {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddInventoryDialog(),
        child: const Icon(Icons.add),
      ),
      body: globalInventory.isEmpty
          ? const Center(child: Text('Koi maal add nahi hai. Niche + button dabayein.'))
          : ListView.builder(
              itemCount: globalInventory.length,
              itemBuilder: (context, index) {
                final item = globalInventory[index];
                return Card(
                  child: ListTile(
                    title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Khareed Rate: ₹${item.purchasePrice} | Bechne Rate: ₹${item.sellingPrice}\nLaya Date: ${item.dateAdded.day}/${item.dateAdded.month}/${item.dateAdded.year}'),
                    trailing: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: item.quantity > 5 ? Colors.green.shade100 : Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Stock: ${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                );
              },
            ),
    );
  }

  // Add Item Dialog
  void showAddInventoryDialog() {
    final nameController = TextEditingController();
    final pPriceController = TextEditingController();
    final sPriceController = TextEditingController();
    final qtyController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Naya Maal Add Karein'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Item Ka Naam (e.g. Laddu Gopal Dress 2No)')),
              TextField(controller: pPriceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Kharid Price (Purchase)')),
              TextField(controller: sPriceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Bechne Ka Price (Selling)')),
              TextField(controller: qtyController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Kitna Maal Laye (Quantity)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && qtyController.text.isNotEmpty) {
                setState(() {
                  globalInventory.add(InventoryItem(
                    id: DateTime.now().toString(),
                    name: nameController.text,
                    purchasePrice: double.tryParse(pPriceController.text) ?? 0.0,
                    sellingPrice: double.tryParse(sPriceController.text) ?? 0.0,
                    quantity: int.tryParse(qtyController.text) ?? 0,
                    dateAdded: DateTime.now(),
                  ));
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  // Sales Page
  Widget buildSalesTab() {
    return Center(
      child: ElevatedButton.icon(
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Nayi Bikri / Bill Banayein', style: TextStyle(fontSize: 18)),
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const NewSaleScreen())).then((_) => setState(() {}));
        },
      ),
    );
  }
}

// New Sale Screen
class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  final customerController = TextEditingController();
  List<SaleItem> currentCart = [];

  void addItemToCart(InventoryItem invItem, int qty, double customPrice) {
    if (invItem.quantity < qty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stock mein itna maal nahi hai!')));
      return;
    }
    setState(() {
      currentCart.add(SaleItem(
        itemName: invItem.name,
        quantity: qty,
        pricePerUnit: customPrice,
        purchasePricePerUnit: invItem.purchasePrice,
      ));
      invItem.quantity -= qty; // Stock kam kar rahe hain
    });
  }

  @override
  Widget build(BuildContext context) {
    double totalBill = currentCart.fold(0.0, (sum, item) => sum + (item.pricePerUnit * item.quantity));
    double totalProfit = currentCart.fold(0.0, (sum, item) => sum + ((item.pricePerUnit - item.purchasePricePerUnit) * item.quantity));

    return Scaffold(
      appBar: AppBar(title: const Text('Nayi Bikri Enter Karein')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: customerController, decoration: const InputDecoration(labelText: 'Grahak Ka Naam')),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => showSelectProductDialog(),
              child: const Text('Saamaan Add Karein'),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: currentCart.length,
                itemBuilder: (context, index) {
                  final item = currentCart[index];
                  return ListTile(
                    title: Text(item.itemName),
                    subtitle: Text('${item.quantity} Pcs x ₹${item.pricePerUnit}'),
                    trailing: Text('₹${item.quantity * item.pricePerUnit}'),
                  );
                },
              ),
            ),
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Bill: ₹$totalBill', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                      onPressed: currentCart.isEmpty
                          ? null
                          : () {
                              globalSales.add(SaleRecord(
                                id: DateTime.now().toString(),
                                customerName: customerController.text.isEmpty ? 'Cash Grahak' : customerController.text,
                                items: List.from(currentCart),
                                totalAmount: totalBill,
                                totalProfit: totalProfit,
                                date: DateTime.now(),
                              ));
                              Navigator.pop(context);
                            },
                      child: const Text('Bill Save Karein'),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  void showSelectProductDialog() {
    InventoryItem? selectedItem;
    final qtyController = TextEditingController(text: '1');
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Maal Chunein'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButton<InventoryItem>(
                  isExpanded: true,
                  hint: const Text('Saamaan Select Karein'),
                  value: selectedItem,
                  items: globalInventory.map((item) {
                    return DropdownMenuItem(
                      value: item,
                      child: Text('${item.name} (Stock: ${item.quantity})'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setDialogState(() {
                      selectedItem = val;
                      if (val != null) {
                        priceController.text = val.sellingPrice.toString();
                      }
                    });
                  },
                ),
                TextField(controller: qtyController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Kitna Diya (Quantity)')),
                TextField(controller: priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Kitne Rate Par Diya (Per Unit)')),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  if (selectedItem != null) {
                    addItemToCart(
                      selectedItem!,
                      int.tryParse(qtyController.text) ?? 1,
                      double.tryParse(priceController.text) ?? selectedItem!.sellingPrice,
                    );
                    Navigator.pop(context);
                  }
                },
                child: const Text('Cart Mein Daalein'),
              )
            ],
          );
        },
      ),
    );
  }
}
