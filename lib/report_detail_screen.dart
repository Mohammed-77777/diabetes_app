import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportDetailScreen extends StatefulWidget {
  final String title;
  final String dateFrom;
  final String dateTo;

  const ReportDetailScreen({
    super.key,
    required this.title,
    required this.dateFrom,
    required this.dateTo,
  });

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> glucoseReadings = [];
  List<Map<String, dynamic>> bpReadings = [];

  double avgGlucose = 0;
  double maxGlucose = 0;
  double minGlucose = 0;
  int normalCount = 0;
  int highCount = 0;
  int lowCount = 0;
  double avgSystolic = 0;
  double avgDiastolic = 0;

  @override
  void initState() {
    super.initState();
    loadReportData();
  }

  Future<void> loadReportData() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final glucoseSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('glucose_readings')
        .orderBy('date')
        .get();

    final bpSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('bp_readings')
        .orderBy('date')
        .get();

    final filteredGlucose = glucoseSnap.docs
        .map((d) => d.data())
        .where((d) =>
            d['date'] != null &&
            d['date'].compareTo(widget.dateFrom) >= 0 &&
            d['date'].compareTo(widget.dateTo) <= 0)
        .toList();

    final filteredBP = bpSnap.docs
        .map((d) => d.data())
        .where((d) =>
            d['date'] != null &&
            d['date'].compareTo(widget.dateFrom) >= 0 &&
            d['date'].compareTo(widget.dateTo) <= 0)
        .toList();

    if (filteredGlucose.isNotEmpty) {
      final values =
          filteredGlucose.map((d) => (d['value'] as num).toDouble()).toList();
      avgGlucose = values.reduce((a, b) => a + b) / values.length;
      maxGlucose = values.reduce((a, b) => a > b ? a : b);
      minGlucose = values.reduce((a, b) => a < b ? a : b);
      normalCount = values.where((v) => v >= 70 && v <= 140).length;
      highCount = values.where((v) => v > 140).length;
      lowCount = values.where((v) => v < 70).length;
    }

    if (filteredBP.isNotEmpty) {
      final systolicVals =
          filteredBP.map((d) => (d['systolic'] as num).toDouble()).toList();
      final diastolicVals =
          filteredBP.map((d) => (d['diastolic'] as num).toDouble()).toList();
      avgSystolic =
          systolicVals.reduce((a, b) => a + b) / systolicVals.length;
      avgDiastolic =
          diastolicVals.reduce((a, b) => a + b) / diastolicVals.length;
    }

    setState(() {
      glucoseReadings = filteredGlucose;
      bpReadings = filteredBP;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a73e8),
        foregroundColor: Colors.white,
        title: Text(widget.title),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a73e8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Report Summary',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(widget.title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.dateFrom} → ${widget.dateTo}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _SummaryBadge(
                                label: 'Glucose readings',
                                value: '${glucoseReadings.length}'),
                            const SizedBox(width: 12),
                            _SummaryBadge(
                                label: 'BP readings',
                                value: '${bpReadings.length}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (glucoseReadings.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Text(
                          'No glucose readings found for this date range.',
                          style: TextStyle(color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else ...[
                    const Text('Glucose Analysis',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _StatBox(
                            label: 'Average',
                            value:
                                '${avgGlucose.toStringAsFixed(1)} mg/dL',
                            color: const Color(0xFF1a73e8)),
                        const SizedBox(width: 10),
                        _StatBox(
                            label: 'Highest',
                            value:
                                '${maxGlucose.toStringAsFixed(1)} mg/dL',
                            color: const Color(0xFFD85A30)),
                        const SizedBox(width: 10),
                        _StatBox(
                            label: 'Lowest',
                            value:
                                '${minGlucose.toStringAsFixed(1)} mg/dL',
                            color: const Color(0xFF0F6E56)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatusCount(
                              label: 'Normal',
                              count: normalCount,
                              color: const Color(0xFF0F6E56),
                              bg: const Color(0xFFE1F5EE)),
                          _StatusCount(
                              label: 'High',
                              count: highCount,
                              color: const Color(0xFF712B13),
                              bg: const Color(0xFFFAECE7)),
                          _StatusCount(
                              label: 'Low',
                              count: lowCount,
                              color: const Color(0xFF0C447C),
                              bg: const Color(0xFFE6F1FB)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Glucose Readings',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...glucoseReadings.map((r) {
                      final value = (r['value'] as num).toDouble();
                      final isHigh = value > 140;
                      final isLow = value < 70;
                      String status = 'Normal';
                      Color statusColor = const Color(0xFF0F6E56);
                      Color statusBg = const Color(0xFFE1F5EE);
                      if (isHigh) {
                        status = 'High';
                        statusColor = const Color(0xFF712B13);
                        statusBg = const Color(0xFFFAECE7);
                      } else if (isLow) {
                        status = 'Low';
                        statusColor = const Color(0xFF0C447C);
                        statusBg = const Color(0xFFE6F1FB);
                      }
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${value.toStringAsFixed(1)} mg/dL',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                  Text(
                                    '${r['date']} — ${r['time']}',
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(status,
                                  style: TextStyle(
                                      color: statusColor, fontSize: 11)),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  if (bpReadings.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('Blood Pressure Analysis',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                const Text('Avg Systolic',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(
                                  '${avgSystolic.toStringAsFixed(0)} mmHg',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1a73e8)),
                                ),
                              ],
                            ),
                          ),
                          const Text('/',
                              style: TextStyle(
                                  fontSize: 24, color: Colors.grey)),
                          Expanded(
                            child: Column(
                              children: [
                                const Text('Avg Diastolic',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(
                                  '${avgDiastolic.toStringAsFixed(0)} mmHg',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1a73e8)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...bpReadings.map((r) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${r['systolic']} / ${r['diastolic']} mmHg',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                    ),
                                    Text(
                                      '${r['date']} — ${r['time']}',
                                      style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryBadge({required this.label, required this.value});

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
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatBox(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(label,
                style:
                    const TextStyle(color: Colors.grey, fontSize: 11)),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _StatusCount extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color bg;
  const _StatusCount(
      {required this.label,
      required this.count,
      required this.color,
      required this.bg});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration:
              BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Center(
            child: Text('$count',
                style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style:
                const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}