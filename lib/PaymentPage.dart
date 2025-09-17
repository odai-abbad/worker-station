import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_stripe/flutter_stripe.dart';

class PaymentPage extends StatefulWidget {
  @override
  _PaymentPageState createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final TextEditingController _amountController = TextEditingController();
  final String cloudFunctionUrl = 'https://wild-haze-60bd.odai-abbad.workers.dev/';

  Future<void> makePayment() async {
    try {
      final amount = (double.parse(_amountController.text) * 100).toInt();

      
      final response = await http.post(
        Uri.parse(cloudFunctionUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'amount': amount}),
      );

      final data = json.decode(response.body);

      if (response.statusCode != 200) {
        print('خطأ: $data');
        return;
      }

   
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: data['clientSecret'],
          merchantDisplayName: 'Test Store',
          style: ThemeMode.light,
        ),
      );

      // عرض شاشة الدفع
      await Stripe.instance.presentPaymentSheet();

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم الدفع بنجاح ✅')));
    } catch (e) {
      print('خطأ أثناء الدفع: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل الدفع ❌')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('الدفع')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'المبلغ بالدولار'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: makePayment,
              child: Text('ادفع الآن'),
            ),
          ],
        ),
      ),
    );
  }
}
