import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/data_service.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataService = context.read<DataService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: dataService.booksStream(),
        builder: (context, booksSnapshot) {
          if (!booksSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final books = booksSnapshot.data!.docs;
          final totalBooks = books.length;
          final availableBooks = books.where((doc) => (doc.data() as Map<String, dynamic>)['available'] == true).length;

          return StreamBuilder<QuerySnapshot>(
            stream: dataService.loansStream(''),
            builder: (context, loansSnapshot) {
              if (!loansSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final loans = loansSnapshot.data!.docs;
              final totalLoans = loans.length;
              final activeLoans = loans.where((doc) => (doc.data() as Map<String, dynamic>)['returnDate'] == null).length;

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text('Tổng số sách: $totalBooks', style: const TextStyle(fontSize: 18)),
                    Text('Sách còn lại: $availableBooks', style: const TextStyle(fontSize: 18)),
                    Text('Tổng lượt mượn: $totalLoans', style: const TextStyle(fontSize: 18)),
                    Text('Đang mượn: $activeLoans', style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 20),
                    const Text('Biểu đồ trạng thái sách', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sections: [
                            PieChartSectionData(
                              value: availableBooks.toDouble(),
                              title: 'Còn sách',
                              color: Colors.green,
                            ),
                            PieChartSectionData(
                              value: (totalBooks - availableBooks).toDouble(),
                              title: 'Đã mượn',
                              color: Colors.red,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}