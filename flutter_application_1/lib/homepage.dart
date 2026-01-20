import 'package:flutter/material.dart';
import 'package:flutter_application_1/login_page.dart';
import 'package:flutter_application_1/pages/cart_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final _supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();

  final _productsStream = Supabase.instance.client
      .from('products')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false);

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _addProduct() async {
    try {
      await _supabase.from('products').insert({
        'name': _nameController.text,
        'price': double.tryParse(_priceController.text) ?? 0,
        'stock': int.tryParse(_stockController.text) ?? 0,
        'image_url': _imageController.text,
      });
      _showSnack("Product Added");
      _clearControllers();
    } catch (e) {
      _showSnack("Error: $e");
    }
  }

  Future<void> _updateProduct(String id) async {
    try {
      await _supabase
          .from('products')
          .update({
            'name': _nameController.text,
            'price': double.tryParse(_priceController.text) ?? 0,
            'stock': int.tryParse(_stockController.text) ?? 0,
            'image_url': _imageController.text,
          })
          .eq('id', id);

      _showSnack("Product Updated");
      _clearControllers();
    } catch (e) {
      _showSnack("Error: $e");
    }
  }

  Future<void> _deleteProduct(String id) async {
    try {
      await _supabase.from('products').delete().eq('id', id);
      _showSnack("Product Deleted");
    } catch (e) {
      _showSnack("Error: $e");
    }
  }

  void _clearControllers() {
    _nameController.clear();
    _priceController.clear();
    _stockController.clear();
    _imageController.clear();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("E-commerce"),
        backgroundColor: Colors.black45,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _supabase.auth.signOut();
              if (context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              }
            },
          ),
        ],
      ),
      body: StreamBuilder(
        stream: _productsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
            return const Center(child: Text("No products found"));
          }

          final products = snapshot.data as List;

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.9,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              final id = product['id'].toString();
              final name = product['name'] ?? '';
              final price = product['price'] ?? 0;
              final stock = product['stock'] ?? 0;
              final imageUrl = product['image_url'];

              return Card(
                elevation: 4,
                child: Column(
                  children: [
                    Expanded(
                      child: imageUrl != null
                          ? Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.image_not_supported),
                            )
                          : const Icon(Icons.shopping_bag, size: 48),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          Text(
                            name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text("\$${price.toString()}"),
                          Text("Stock: $stock"),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () {
                                  _nameController.text = name;
                                  _priceController.text = price.toString();
                                  _stockController.text = stock.toString();
                                  _imageController.text = imageUrl ?? '';

                                  showDialog(
                                    context: context,
                                    builder: (_) => SimpleDialog(
                                      title: const Text("Update Product"),
                                      contentPadding: const EdgeInsets.all(20),
                                      children: [
                                        Form(
                                          key: _formKey,
                                          child: Column(
                                            children: [
                                              TextFormField(
                                                controller: _nameController,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText: "Name",
                                                    ),
                                                validator: (v) => v!.isEmpty
                                                    ? "Required"
                                                    : null,
                                              ),
                                              TextFormField(
                                                controller: _priceController,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText: "Price",
                                                    ),
                                                keyboardType:
                                                    TextInputType.number,
                                              ),
                                              TextFormField(
                                                controller: _stockController,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText: "Stock",
                                                    ),
                                                keyboardType:
                                                    TextInputType.number,
                                              ),
                                              TextFormField(
                                                controller: _imageController,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText: "Image URL",
                                                    ),
                                              ),
                                              const SizedBox(height: 20),
                                              ElevatedButton(
                                                onPressed: () {
                                                  if (_formKey.currentState!
                                                      .validate()) {
                                                    _updateProduct(id);
                                                    Navigator.pop(context);
                                                  }
                                                },
                                                child: const Text("Update"),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text("Delete Product"),
                                      content: Text(
                                        "Are you sure you want to delete $name?",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text("Cancel"),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            _deleteProduct(id);
                                            Navigator.pop(context);
                                          },
                                          child: const Text(
                                            "Delete",
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add_shopping_cart),
                            label: const Text("Add to Cart"),
                            onPressed: () {
                              final cart = CartService();
                              cart.addItem(
                                CartItem(
                                  id: product['id'],
                                  name: name,
                                  price: (price as num).toDouble(),
                                  imageUrl: imageUrl ?? '',
                                ),
                              );
                              _showSnack("Added to cart");
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black45,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          _clearControllers();
          showDialog(
            context: context,
            builder: (_) => SimpleDialog(
              title: const Text("Add Product"),
              contentPadding: const EdgeInsets.all(20),
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(labelText: "Name"),
                        validator: (v) => v!.isEmpty ? "Required" : null,
                      ),
                      TextFormField(
                        controller: _priceController,
                        decoration: const InputDecoration(labelText: "Price"),
                        keyboardType: TextInputType.number,
                      ),
                      TextFormField(
                        controller: _stockController,
                        decoration: const InputDecoration(labelText: "Stock"),
                        keyboardType: TextInputType.number,
                      ),
                      TextFormField(
                        controller: _imageController,
                        decoration: const InputDecoration(
                          labelText: "Image URL",
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _addProduct();
                            Navigator.pop(context);
                          }
                        },
                        child: const Text("Add"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
