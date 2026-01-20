import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_application_1/widget/input_field.dart';
import 'package:flutter_application_1/pages/cart_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final CartService _cartService = CartService();
  final _supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _cardExpiryController = TextEditingController();

  bool _isProcessing = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    super.dispose();
  }

  Future<void> _processCheckout() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        _showSnack("Please login to checkout");
        setState(() {
          _isProcessing = false;
        });
        return;
      }

      final totalAmount = _cartService.totalPrice;
      final totalItems = _cartService.totalItems;
      final cartItems = _cartService.items.map((item) => item.toMap()).toList();

      final orderData = {
        'user_id': user.id,
        'total_amount': totalAmount,
        'total_items': totalItems,
        'shipping_name': _nameController.text.trim(),
        'shipping_address': _addressController.text.trim(),
        'shipping_phone': _phoneController.text.trim(),
        'status': 'completed',
        'items': cartItems,
      };

      await _supabase.from('orders').insert(orderData);
      _cartService.clearCart();

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: const Text("Order Placed Successfully!"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Total Amount: \$${totalAmount.toStringAsFixed(2)}"),
                const SizedBox(height: 8),
                Text("Total Items: $totalItems"),
                const SizedBox(height: 16),
                const Text("Thank you for your purchase!"),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      _showSnack("Error processing checkout: $e");
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Checkout"),
        backgroundColor: Colors.black45,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Order Summary",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total Items:"),
                          Text("${_cartService.totalItems}"),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Amount:",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "\$${_cartService.totalPrice.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                "Shipping Information",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              InputField(
                controller: _nameController,
                keyboardType: TextInputType.text,
                label: "Full Name",
                hint: "Enter your full name",
                icon: Icons.person,
                validator: (value) {
                  if (value.isEmpty) {
                    return "Field is empty!!";
                  } else if (!RegExp(
                    r"^[A-Z][a-z \.]+(?: [A-Z][a-z]+)*$",
                  ).hasMatch(value)) {
                    return "Invalid Format!!";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              InputField(
                controller: _addressController,
                keyboardType: TextInputType.streetAddress,
                label: "Address",
                hint: "Enter your address",
                icon: Icons.home,
                validator: (value) {
                  if (value!.isEmpty) {
                    return "Address is required";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              InputField(
                controller: _phoneController,
                keyboardType: TextInputType.number,
                label: "Phone Number",
                hint: "Enter your phone number",
                icon: Icons.phone,
                validator: (value) {
                  if (value!.isEmpty) {
                    return "Phone number is required";
                  } else if (!RegExp(r"^\d+$").hasMatch(value)) {
                    return "Invalid Format!!Numbers only";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              const Text(
                "Payment Information",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              InputField(
                controller: _cardNumberController,
                keyboardType: TextInputType.number,
                label: "Card Number",
                hint: "Enter card number",
                icon: Icons.credit_card,
                validator: (value) {
                  if (value!.isEmpty) {
                    return "Card number is required";
                  }
                  if (value.length < 8) {
                    return "Must be more than 8digits";
                  } else if (!RegExp(r"^\d+$").hasMatch(value)) {
                    return "Invalid Format!!Numbers only";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: InputField(
                      controller: _cardExpiryController,
                      keyboardType: TextInputType.text,
                      label: "Expiry (MM/YY)",
                      hint: "MM/YY",
                      icon: Icons.calendar_today,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return "Required";
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _processCheckout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black45,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isProcessing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Complete Purchase",
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
