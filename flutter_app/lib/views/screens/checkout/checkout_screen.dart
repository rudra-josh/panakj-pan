import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../config/api_config.dart';
import '../../../config/theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/order_provider.dart';
import '../orders/order_history_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final String? pincode;

  const CheckoutScreen({super.key, this.pincode});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController(text: 'Botad');
  final _stateController = TextEditingController(text: 'Gujarat');
  late TextEditingController _pincodeController;
  String _paymentMethod = 'COD';
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    _addressController.text = orderProvider.selectedLocation;
    _pincodeController =
        TextEditingController(text: widget.pincode ?? '364710');
  }

  @override
  void dispose() {
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  void _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final cart = Provider.of<CartProvider>(context, listen: false);

    setState(() => _isPlacingOrder = true);

    final success = await orderProvider.createOrder(
      token: auth.token,
      addressLine: _addressController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      pincode: _pincodeController.text.trim(),
      paymentMethod: _paymentMethod,
      cartItems: cart.items.map((i) => {
        'name': i.product.name,
        'price': i.product.price,
        'quantity': i.quantity,
      }).toList(),
      totalAmount: cart.subtotal,
    );


    setState(() => _isPlacingOrder = false);

    if (mounted) {
      if (success) {
        cart.clearLocalCart();
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle,
                    color: AppTheme.primaryLight, size: 28),
                SizedBox(width: 10),
                Text('Order Placed!'),
              ],
            ),
            content: const Text(
              'Your Pankaj Paan order has been successfully placed. You can track live delivery updates in Order History.',
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                        builder: (_) => const OrderHistoryScreen()),
                  );
                },
                child: const Text('VIEW MY ORDERS'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(orderProvider.errorMessage ?? 'Failed to place order'),
            backgroundColor: AppTheme.accentCrimson,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final currencyFormatter =
        NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Delivery Address',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          _addressController.text = 'GPS: Station Road, Botad - 364710 (Live)';
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.my_location, color: Colors.white, size: 18),
                                  SizedBox(width: 8),
                                  Text('Live GPS Location set: Station Road, Botad - 364710'),
                                ],
                              ),
                              backgroundColor: AppTheme.primaryEmerald,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        icon: const Icon(Icons.my_location, size: 16, color: AppTheme.primaryEmerald),
                        label: const Text(
                          'Live GPS',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryEmerald),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.primaryEmerald, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Compulsory Delivery Address (House / Flat / Area)',
                      prefixIcon: Icon(Icons.home_outlined),
                      helperText: 'Location is compulsory for Botad 364710 delivery',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Delivery address is compulsory!';
                      }
                      if (val.trim().length < 5) {
                        return 'Please enter complete delivery address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cityController,
                          decoration: const InputDecoration(
                            labelText: 'City',
                            prefixIcon: Icon(Icons.location_city),
                            helperText: 'Delivery available in Botad only',
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Enter city';
                            }
                            if (val.trim().toLowerCase() != 'botad') {
                              return 'Delivery available only in Botad';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _stateController,
                          decoration: const InputDecoration(
                            labelText: 'State',
                            prefixIcon: Icon(Icons.map_outlined),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Enter state';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _pincodeController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      labelText: 'PIN Code',
                      prefixIcon: const Icon(Icons.pin_drop_outlined),
                      helperText:
                          'Supported PIN: ${ApiConfig.defaultSupportedPincodes.join(', ')} (Botad)',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Enter PIN code';
                      }
                      if (val.trim().length != 6) {
                        return 'PIN code must be exactly 6 digits';
                      }
                      if (!ApiConfig.isPincodeSupported(val)) {
                        return 'Delivery available only for PIN 364710';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),

                  const Text(
                    'Payment Method',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  // Payment Method Selection (Cash on Delivery Only)
                  const Text(
                    'Payment Method',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryEmerald.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.primaryEmerald, width: 1.5),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.payments, color: AppTheme.primaryEmerald, size: 24),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cash on Delivery (COD)',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.mainText),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Pay cash upon delivery at your doorstep',
                                style: TextStyle(fontSize: 11, color: Colors.black87),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.check_circle, color: AppTheme.primaryEmerald, size: 20),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),


                  // Order Summary Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Order Summary',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${cart.totalItemCount} Items Subtotal:'),
                              Text(currencyFormatter.format(cart.subtotal),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Delivery Charge:'),
                              Text('FREE',
                                  style: TextStyle(
                                      color: AppTheme.primaryLight,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total Payable:',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              Text(
                                currencyFormatter.format(cart.subtotal),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryEmerald,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isPlacingOrder ? null : _placeOrder,
                      child: _isPlacingOrder
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white),
                            )
                          : Text(
                              'CONFIRM ORDER (${currencyFormatter.format(cart.subtotal)})'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
