import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PredictionScreen extends StatefulWidget {
  const PredictionScreen({super.key});

  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  bool isLoading = true;
  List<double> readings = [];
  List<Map<String, dynamic>> predictions = [];
  String message = '';

  @override
  void initState() {
    super.initState();
    loadAndPredict();
  }

  Future<void> loadAndPredict() async {
    setState(() => isLoading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('glucose_readings')
          .orderBy('createdAt', descending: false)
          .get();

      readings = snapshot.docs
          .map((d) => (d.data()['value'] as num).toDouble())
          .toList();

      if (readings.length < 2) {
        setState(() {
          message = 'You need at least 2 glucose readings to generate predictions. Keep logging your readings daily!';
          isLoading = false;
        });
        return;
      }

      predictions = _generatePredictions(readings);
      setState(() => isLoading = false);
    } catch (e) {
      setState(() {
        message = 'Error loading predictions. Please try again.';
        isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _generatePredictions(List<double> data) {
    double avg = data.reduce((a, b) => a + b) / data.length;
    double trend = 0;
    if (data.length >= 2) {
      trend = (data.last - data.first) / data.length;
    }

    List<Map<String, dynamic>> result = [];
    for (int i = 1; i <= 7; i++) {
      double predicted = data.last + (trend * i);
      predicted = double.parse(predicted.toStringAsFixed(1));
      String risk = 'Normal';
      Color riskColor = const Color(0xFF0F6E56);
      Color riskBg = const Color(0xFFE1F5EE);
      if (predicted >= 200) {
        risk = 'High risk';
        riskColor = const Color(0xFF712B13);
        riskBg = const Color(0xFFFAECE7);
      } else if (predicted >= 140) {
        risk = 'Elevated';
        riskColor = const Color(0xFF633806);
        riskBg = const Color(0xFFFAEEDA);
      } else if (predicted < 70) {
        risk = 'Low';
        riskColor = const Color(0xFF0C447C);
        riskBg = const Color(0xFFE6F1FB);
      }
      result.add({
        'day': i == 1 ? 'Tomorrow' : 'Day $i',
        'value': predicted,
        'risk': risk,
        'riskColor': riskColor,
        'riskBg': riskBg,
      });
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a73e8),
        foregroundColor: Colors.white,
        title: const Text('Data Prediction'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadAndPredict,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : message != ''
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.auto_graph,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1a73e8),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'AI Glucose Forecast',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Based on ${readings.length} recorded readings',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 13),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                _MiniStat(
                                  label: 'Current avg',
                                  value:
                                      '${(readings.reduce((a, b) => a + b) / readings.length).toStringAsFixed(1)} mg/dL',
                                ),
                                const SizedBox(width: 12),
                                _MiniStat(
                                  label: 'Tomorrow',
                                  value:
                                      '${predictions[0]['value']} mg/dL',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        '7-Day Forecast',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      ...predictions.map((p) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p['day'],
                                        style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 12),
                                      ),
                                      Text(
                                        '${p['value']} mg/dL',
                                        style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: p['riskBg'],
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    p['risk'],
                                    style: TextStyle(
                                        color: p['riskColor'],
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          )),
                      const SizedBox(height: 16),
                      if (predictions.any((p) => p['risk'] != 'Normal'))
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAECE7),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: const Color(0xFFF0997B)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.warning_amber,
                                  color: Color(0xFF712B13)),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Risk detected in your forecast. Consider consulting your doctor.',
                                  style: TextStyle(
                                      color: Color(0xFF712B13),
                                      fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F1FB),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.info_outline,
                                color: Color(0xFF185FA5)),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Predictions improve with more daily readings. Keep logging for better accuracy.',
                                style: TextStyle(
                                    color: Color(0xFF185FA5),
                                    fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style:
                    const TextStyle(color: Colors.white70, fontSize: 11)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}