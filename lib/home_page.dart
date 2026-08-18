import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic> dashboardData = {};
  List<String> labels = [];
  List<double> sales = [];
  List<double> expenses = [];
  List<double> profit = [];

  bool isLoading = true;  // <-- Add loading flag

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    setState(() {
      isLoading = true;  // show loading before fetch
    });

    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1/dahonatmesa/public/api/dashboard-apiIndex'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          dashboardData = data;
          labels = List<String>.from(jsonDecode(data['labels']));
          sales = List<double>.from(jsonDecode(data['salesArray']).map((x) => x.toDouble()));
          expenses = List<double>.from(jsonDecode(data['expensesArray']).map((x) => x.toDouble()));
          profit = List<double>.from(jsonDecode(data['profitArray']).map((x) => x.toDouble()));
          isLoading = false;  // done loading
        });
      } else {
        throw Exception('Failed to load dashboard data');
      }
    } catch (e) {
      print('Error fetching data: $e');
      setState(() {
        isLoading = false; // stop loading on error too
      });
    }
  }

  Widget buildChart(List<double> values, Color color) {
    return LineChart(
      LineChartData(
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                int index = value.toInt();
                if (index < labels.length) {
                  return Text(labels[index], style: TextStyle(fontSize: 10));
                }
                return Text('');
              },
              interval: 1,
            ),
          ),
        ),
        gridData: FlGridData(show: true),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: values.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
            isCurved: true,
            color: color,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dashboard Overview')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Data Cards
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      buildCard("Profit", dashboardData['profit']?.toString() ?? '0', Colors.green),
                      buildCard("Sales", dashboardData['sales']?.toString() ?? '0', Colors.blue),
                      buildCard("Expenses", dashboardData['expenses']?.toString() ?? '0', Colors.red),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Example of Chart usage (you can add more if needed)
                  Text('Sales Chart', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 200, child: buildChart(sales, Colors.blue)),
                  const SizedBox(height: 20),
                  
                  Text('Expenses Chart', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 200, child: buildChart(expenses, Colors.red)),
                  const SizedBox(height: 20),

                  Text('Profit Chart', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 200, child: buildChart(profit, Colors.green)),
                ],
              ),
            ),
    );
  }

  Widget buildCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 6.0),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color),
        ),
        child: Column(
          children: [
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
            SizedBox(height: 8),
            Text("₱ $value", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}
