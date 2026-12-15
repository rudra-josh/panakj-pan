import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../providers/order_provider.dart';

class AddressItem {
  String id;
  String title; // Home, Work, Other
  String addressLine;
  String city;
  String state;
  String pincode;
  bool isDefault;

  AddressItem({
    required this.id,
    required this.title,
    required this.addressLine,
    required this.city,
    required this.state,
    required this.pincode,
    this.isDefault = false,
  });

  String get fullLocation => '$addressLine, $city - $pincode';
}

class AddressManagementSheet extends StatefulWidget {
  const AddressManagementSheet({super.key});

  @override
  State<AddressManagementSheet> createState() => _AddressManagementSheetState();
}

class _AddressManagementSheetState extends State<AddressManagementSheet> {
  final List<AddressItem> _addresses = [
    AddressItem(
      id: '1',
      title: 'Home',
      addressLine: 'Station Road, Near Bus Stand',
      city: 'Botad',
      state: 'Gujarat',
      pincode: '364710',
      isDefault: true,
    ),
    AddressItem(
      id: '2',
      title: 'Work',
      addressLine: 'Paliyad Road, Opposite Clock Tower',
      city: 'Botad',
      state: 'Gujarat',
      pincode: '364710',
      isDefault: false,
    ),
    AddressItem(
      id: '3',
      title: 'Friend\'s Place',
      addressLine: 'Salangpur Road, Green City Society',
      city: 'Botad',
      state: 'Gujarat',
      pincode: '364710',
      isDefault: false,
    ),
  ];

  void _showAddEditAddressModal([AddressItem? existing]) {
    final titleController = TextEditingController(text: existing?.title ?? 'Home');
    final lineController = TextEditingController(text: existing?.addressLine ?? '');
    final cityController = TextEditingController(text: existing?.city ?? 'Botad');
    final pincodeController = TextEditingController(text: existing?.pincode ?? '364710');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      existing == null ? '➕ Add Delivery Address' : '✏️ Edit Address',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.mainText,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Address Label (e.g. Home, Work, Shop)',
                    prefixIcon: Icon(Icons.label_outlined, color: AppTheme.primaryPaanGreen),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter label' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: lineController,
                  decoration: const InputDecoration(
                    labelText: 'Street Address / Flat / Building',
                    prefixIcon: Icon(Icons.home_outlined, color: AppTheme.primaryPaanGreen),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter street address' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: cityController,
                        decoration: const InputDecoration(
                          labelText: 'City',
                          prefixIcon: Icon(Icons.location_city, color: AppTheme.primaryPaanGreen),
                        ),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Enter city' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: pincodeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Pincode',
                          prefixIcon: Icon(Icons.pin_drop_outlined, color: AppTheme.primaryPaanGreen),
                        ),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Enter pincode' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        setState(() {
                          if (existing == null) {
                            _addresses.add(
                              AddressItem(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                title: titleController.text.trim(),
                                addressLine: lineController.text.trim(),
                                city: cityController.text.trim(),
                                state: 'Gujarat',
                                pincode: pincodeController.text.trim(),
                                isDefault: _addresses.isEmpty,
                              ),
                            );
                          } else {
                            existing.title = titleController.text.trim();
                            existing.addressLine = lineController.text.trim();
                            existing.city = cityController.text.trim();
                            existing.pincode = pincodeController.text.trim();
                          }
                        });
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(existing == null ? 'Address added successfully' : 'Address updated'),
                            backgroundColor: AppTheme.primaryPaanGreen,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryPaanGreen,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(existing == null ? 'Save Address' : 'Update Address'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _setDefault(AddressItem item) {
    setState(() {
      for (var a in _addresses) {
        a.isDefault = (a.id == item.id);
      }
    });

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    orderProvider.setSelectedLocation(item.fullLocation);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Default delivery address updated to ${item.title}'),
        backgroundColor: AppTheme.primaryPaanGreen,
      ),
    );
  }

  void _deleteAddress(AddressItem item) {
    if (_addresses.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must keep at least one delivery address'),
          backgroundColor: AppTheme.offerDiscountRed,
        ),
      );
      return;
    }

    setState(() {
      _addresses.removeWhere((a) => a.id == item.id);
      if (item.isDefault && _addresses.isNotEmpty) {
        _addresses.first.isDefault = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Address deleted')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Delivery Addresses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt),
            onPressed: () => _showAddEditAddressModal(),
            tooltip: 'Add Address',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Infobox
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryPaanGreen.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primaryPaanGreen.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.primaryPaanGreen, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Setting a default address automatically selects your delivery location during fast checkout in Botad (364710).',
                      style: TextStyle(fontSize: 12, color: AppTheme.mainText),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            ..._addresses.map((item) {
              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: item.isDefault ? AppTheme.primaryPaanGreen : AppTheme.cardBorder,
                    width: item.isDefault ? 1.5 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                item.title.toLowerCase() == 'home'
                                    ? Icons.home
                                    : item.title.toLowerCase() == 'work'
                                        ? Icons.work
                                        : Icons.location_on,
                                color: AppTheme.primaryPaanGreen,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                item.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.mainText,
                                ),
                              ),
                            ],
                          ),
                          if (item.isDefault)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryPaanGreen,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'DEFAULT',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.addressLine,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        '${item.city}, ${item.state} - ${item.pincode}',
                        style: const TextStyle(fontSize: 13, color: AppTheme.secondaryText),
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (!item.isDefault)
                            TextButton.icon(
                              onPressed: () => _setDefault(item),
                              icon: const Icon(Icons.check_circle_outline, size: 16),
                              label: const Text('Set as Default'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.primaryPaanGreen,
                              ),
                            ),
                          TextButton.icon(
                            onPressed: () => _showAddEditAddressModal(item),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Edit'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.mainText,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _deleteAddress(item),
                            icon: const Icon(Icons.delete_outline, color: AppTheme.offerDiscountRed, size: 20),
                            tooltip: 'Delete',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showAddEditAddressModal(),
                icon: const Icon(Icons.add, color: AppTheme.primaryPaanGreen),
                label: const Text('Add New Delivery Address'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.primaryPaanGreen),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
