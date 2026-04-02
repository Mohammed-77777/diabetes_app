import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddReadingScreen extends StatefulWidget {
  const AddReadingScreen({super.key});

  @override
  State<AddReadingScreen> createState() => _AddReadingScreenState();
}

class _AddReadingScreenState extends State<AddReadingScreen> {
  final glucoseController = TextEditingController();
  final systolicController = TextEditingController();
  final diastolicController = TextEditingController();
  bool isLoading = false;
  String message = '';

  Future<void> saveReading() async {
    if (glucoseController.text == '' ||
        systolicController.text == '' ||
        diastolicController.text == '') {
      setState(() => message = 'Please fill in all fields.');
      return;
    }

    setState(() {
      isLoading = true;
      message = '';
    });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final now = DateTime.now();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('glucose_readings')
          .add({
        'value': double.parse(glucoseController.text),
        'date': now.toIso8601String().split('T')[0],
        'time': '${now.hour}:${now.minute}',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('bp_readings')
          .add({
        'systolic': int.parse(systolicController.text),
        'diastolic': int.parse(diastolicController.text),
        'date': now.toIso8601String().split('T')[0],
        'time': '${now.hour}:${now.minute}',
        'createdAt': FieldValue.serverTimestamp(),
      });

      setState(() => message = 'Reading saved successfully!');
      glucoseController.clear();
      systolicController.clear();
      diastolicController.clear();
    } catch (e) {
      setState(() => message = 'Error saving reading. Please try again.');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a73e8),
        foregroundColor: Colors.white,
        title: const Text('Add Reading'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Blood Glucose',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Glucose level (mg/dL)',
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: glucoseController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1a73e8)),
                    decoration: InputDecoration(
                      hintText: '0',
                      hintStyle: TextStyle(
                          color: Colors.grey.shade300, fontSize: 32),
                      border: InputBorder.none,
                      suffixText: 'mg/dL',
                      suffixStyle:
                          const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),
                  const Divider(),
                  const Text('Normal range: 70 – 140 mg/dL',
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Blood Pressure',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Systolic',
                            style:
                                TextStyle(color: Colors.grey, fontSize: 13)),
                        TextField(
                          controller: systolicController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(
                            hintText: '120',
                            border: InputBorder.none,
                            suffixText: 'mmHg',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Text('/',
                      style: TextStyle(
                          fontSize: 32, color: Colors.grey)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Diastolic',
                            style:
                                TextStyle(color: Colors.grey, fontSize: 13)),
                        TextField(
                          controller: diastolicController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(
                            hintText: '80',
                            border: InputBorder.none,
                            suffixText: 'mmHg',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (message != '')
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  message,
                  style: TextStyle(
                    color: message.contains('success')
                        ? Colors.green
                        : Colors.red,
                    fontSize: 14,
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: isLoading ? null : saveReading,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a73e8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save Reading',
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}