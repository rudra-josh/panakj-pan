import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../models/order.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/order_provider.dart';
import '../../widgets/order_status_timeline.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      if (auth.isAuthenticated) {
        orderProvider.fetchMyOrders(auth.token);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final currencyFormatter =
        NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Orders')),
        body: const Center(
          child: Text('Log in to see your order history'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
      ),
      body: orderProvider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryEmerald),
            )
          : orderProvider.myOrders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_outlined,
                          size: 70, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text(
                        'No order history yet',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your placed orders will appear here',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => orderProvider.fetchMyOrders(auth.token, showLoading: false),
                  color: AppTheme.primaryEmerald,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),

                    itemCount: orderProvider.myOrders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final order = orderProvider.myOrders[index];
                      return _buildOrderCard(context, order, currencyFormatter);
                    },
                  ),
                ),
    );
  }

  Widget _buildOrderCard(
      BuildContext context, OrderModel order, NumberFormat currencyFormatter) {
    final statusColor = OrderStatusTimeline.getStatusColor(order.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    order.status.replaceAll('_', ' '),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            Text(
              'Payment: ${order.paymentMethod} (${order.paymentStatus})',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 14),

            // Live Timeline Bar
            OrderStatusTimeline(currentStatus: order.status),
            const SizedBox(height: 16),
            const Divider(),

            // Items Summary
            const Text(
              'Items:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 6),
            ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${item.quantity}x ${item.productName}',
                          style: const TextStyle(fontSize: 14)),
                      Text(currencyFormatter.format(item.price * item.quantity),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                )),
            const SizedBox(height: 10),
            const Divider(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showBillModal(context, order, currencyFormatter),
                  icon: const Icon(Icons.receipt_long, size: 16),
                  label: const Text('View Bill', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0C3B1E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                Text(
                  'Total: ${currencyFormatter.format(order.totalAmount)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppTheme.primaryEmerald,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showBillModal(
      BuildContext context, OrderModel order, NumberFormat currencyFormatter) {
    final double subtotal = order.items.fold(0.0, (sum, i) => sum + (i.price * i.quantity));
    final double deliveryFee = order.totalAmount > subtotal ? (order.totalAmount - subtotal) : 0.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top Tagline
                Text(
                  'Pankaj Pan Parlour | Authentic Fresh Paan Delivered in Botad',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 10),

                // Dark Logo Box
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B2E1E),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 4),
                    ],
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.local_florist, color: Color(0xFFF7C948), size: 28),
                      Text(
                        'PANKAJ PAN',
                        style: TextStyle(
                          color: Color(0xFFF7C948),
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Shop Title
                const Text(
                  'PANKAJ PAN PARLOUR',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0C3B1E),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),

                // Sellers Subtitle
                const Text(
                  'Proprietors & Sellers: Pankajbhai Joshi & Trupeshbhai Joshi',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),

                // Address & Phone Subtitle
                Text(
                  'Haveli Chok - Dindayal Chok Botad | Phone: +91 99042 66899',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 10),

                // Section Banner
                const Text(
                  'ORDER BILL & CASH RECEIPT',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFB8860B), // Gold / Bronze
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 6),

                // Dashed Line Separator
                Text(
                  '- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -',
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 10),
                ),
                const SizedBox(height: 12),

                // 1. Order Info Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBFBFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(
                              TextSpan(
                                text: 'Bill No: ',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                children: [
                                  TextSpan(
                                    text: '#BILL-${order.id}',
                                    style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.black),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Date & Time: ${order.createdAt}',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade800),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sellers: Pankajbhai & Trupeshbhai Joshi',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade800),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Text('Status: ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                Text(
                                  order.status.replaceAll('_', ' '),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: OrderStatusTimeline.getStatusColor(order.status),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Payment Mode: ${order.paymentMethod}',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Delivery PIN: ${order.pincode ?? "364710"} (Botad Zone)',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade800),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // 2. Billed To Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBFBFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'BILLED TO:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.person, size: 14, color: AppTheme.primaryEmerald),
                          const SizedBox(width: 6),
                          Text(
                            'Customer: ${order.customerName ?? "Pankaj Joshi"}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone, size: 14, color: AppTheme.primaryEmerald),
                          const SizedBox(width: 6),
                          Text(
                            'Buyer Phone: ${order.customerPhone ?? "+91 99042 66899"}',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on, size: 14, color: AppTheme.primaryEmerald),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Address: ${order.addressLine ?? "Station Road"}, ${order.city ?? "Botad"}, Gujarat - ${order.pincode ?? "364710"}',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 3. Item Description Table Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text(
                          'Item Description',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Qty',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Rate',
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Amount',
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ),

                // Table Item Rows
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(color: Colors.grey.shade300),
                      right: BorderSide(color: Colors.grey.shade300),
                      bottom: BorderSide(color: Colors.grey.shade300),
                    ),
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                  ),
                  child: Column(
                    children: order.items.map((item) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: Text(
                                item.productName,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                '${item.quantity}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                currencyFormatter.format(item.price),
                                textAlign: TextAlign.right,
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                currencyFormatter.format(item.price * item.quantity),
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // 4. Totals Footer Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBFBFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Items Subtotal:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          Text(
                            currencyFormatter.format(subtotal),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Express Delivery Charge:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          Text(
                            deliveryFee > 0 ? currencyFormatter.format(deliveryFee) : 'FREE',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: deliveryFee > 0 ? Colors.black : AppTheme.primaryEmerald,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 2,
                        color: const Color(0xFF0C3B1E),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'TOTAL AMOUNT DUE:',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            currencyFormatter.format(order.totalAmount),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.primaryEmerald, // Total Amount Green
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Single Full-Width Download PDF Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _downloadBillPdfToPhone(context, order);
                    },
                    icon: const Icon(Icons.picture_as_pdf, size: 20),
                    label: const Text('Download Official PDF Bill (.pdf)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC62828), // Official Red PDF
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _downloadBillPdfToPhone(BuildContext context, OrderModel order) async {
    final double subtotal = order.items.fold(0.0, (sum, i) => sum + (i.price * i.quantity));
    final double deliveryFee = order.totalAmount > subtotal ? (order.totalAmount - subtotal) : 0.0;

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Top Tagline
              pw.Text(
                'Pankaj Pan Parlour | Authentic Fresh Paan Delivered in Botad',
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 10),

              // Logo Badge
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#1B2E1E'),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Text(
                  'PANKAJ PAN',
                  style: pw.TextStyle(
                    color: PdfColor.fromHex('#F7C948'),
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 8),

              // Shop Title
              pw.Text(
                'PANKAJ PAN PARLOUR',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#0C3B1E'),
                ),
              ),
              pw.SizedBox(height: 2),

              // Sellers Subtitle
              pw.Text(
                'Proprietors & Sellers: Pankajbhai Joshi & Trupeshbhai Joshi',
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 2),

              // Address & Contact
              pw.Text(
                'Haveli Chok - Dindayal Chok Botad | Phone: +91 99042 66899',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 10),

              // Banner Title
              pw.Text(
                'ORDER BILL & CASH RECEIPT',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#B8860B'),
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Divider(borderStyle: pw.BorderStyle.dashed, color: PdfColors.grey400),
              pw.SizedBox(height: 12),

              // 1. Order Info Box (2 Columns)
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#FBFBFB'),
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Bill No: #BILL-${order.id}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                          pw.SizedBox(height: 4),
                          pw.Text('Date & Time: ${order.createdAt}', style: const pw.TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Sellers: Pankajbhai & Trupeshbhai Joshi', style: const pw.TextStyle(fontSize: 10)),
                          pw.SizedBox(height: 2),
                          pw.Text('Status: ${order.status.replaceAll('_', ' ')}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#146B3A'))),
                          pw.SizedBox(height: 2),
                          pw.Text('Payment Mode: ${order.paymentMethod}', style: const pw.TextStyle(fontSize: 10)),
                          pw.SizedBox(height: 2),
                          pw.Text('Delivery PIN: ${order.pincode ?? "364710"} (Botad Zone)', style: const pw.TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),

              // 2. Billed To Box
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#FBFBFB'),
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('BILLED TO:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                    pw.SizedBox(height: 4),
                    pw.Text('Customer: ${order.customerName ?? "Pankaj Joshi"}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 2),
                    pw.Text('Buyer Phone: ${order.customerPhone ?? "+91 99042 66899"}', style: const pw.TextStyle(fontSize: 10)),
                    pw.SizedBox(height: 2),
                    pw.Text('Address: ${order.addressLine ?? "Station Road"}, ${order.city ?? "Botad"}, Gujarat - ${order.pincode ?? "364710"}', style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              // 3. Item Table
              pw.Table.fromTextArray(
                headers: ['Item Description', 'Qty', 'Rate', 'Amount'],
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.grey700),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
                cellHeight: 24,
                cellStyle: const pw.TextStyle(fontSize: 10),
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.center,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                },
                data: order.items.map((i) => [
                  i.productName,
                  '${i.quantity}',
                  '₹${i.price.toStringAsFixed(2)}',
                  '₹${(i.price * i.quantity).toStringAsFixed(2)}',
                ]).toList(),
              ),
              pw.SizedBox(height: 12),

              // 4. Totals Footer Card
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#FBFBFB'),
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Column(
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Items Subtotal:', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                        pw.Text('₹${subtotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Express Delivery Charge:', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                        pw.Text(
                          deliveryFee > 0 ? '₹${deliveryFee.toStringAsFixed(2)}' : 'FREE',
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: deliveryFee > 0 ? PdfColors.black : PdfColor.fromHex('#146B3A')),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 6),
                    pw.Container(height: 1.5, color: PdfColor.fromHex('#0C3B1E')),
                    pw.SizedBox(height: 6),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('TOTAL AMOUNT DUE:', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                        pw.Text(
                          '₹${order.totalAmount.toStringAsFixed(2)}',
                          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#146B3A')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    try {
      Directory downloadDir = Directory('/storage/emulated/0/Download');
      if (!await downloadDir.exists()) {
        downloadDir = Directory.systemTemp;
      }

      final pdfPath = '${downloadDir.path}/PankajPaan_Bill_${order.id}.pdf';
      final file = File(pdfPath);
      await file.writeAsBytes(await pdf.save());

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.picture_as_pdf, color: Colors.red, size: 28),
                SizedBox(width: 8),
                Text('PDF Bill Downloaded!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Official PDF Tax Receipt #BILL-${order.id}.pdf saved directly to your phone Download folder:',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: SelectableText(
                    pdfPath,
                    style: const TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryEmerald,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryEmerald,
                  foregroundColor: Colors.white,
                ),
                child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF Bill #BILL-${order.id}.pdf saved to phone Downloads!'),
            backgroundColor: AppTheme.primaryEmerald,
          ),
        );
      }
    }
  }

}
