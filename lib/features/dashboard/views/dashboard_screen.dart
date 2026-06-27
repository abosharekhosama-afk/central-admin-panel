import 'package:admin_store_app/core/common/widgets/anim/base_screen.dart';
import 'package:admin_store_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:iconsax/iconsax.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});

  final controller = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "لوحة التحكم",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "نظرة عامة (تراكمي)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // --- شبكة الإحصائيات (Users, Stores, Drivers) ---
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.3,
              ),
              children: [
                _buildStreamStatCard(
                  title: "المستخدمين",
                  icon: Iconsax.profile_2user,
                  color: Colors.blue,
                  stream: controller.usersCountStream,
                ),
                _buildStreamStatCard(
                  title: "المتاجر",
                  icon: Iconsax.shop,
                  color: Colors.orange,
                  stream: controller.storesCountStream,
                ),
                _buildStreamStatCard(
                  title: "المناديب (النشطين)",
                  icon: Iconsax.truck_fast,
                  color: Colors.teal,
                  stream: controller.activeDriversCountStream,
                ),
              ],
            ),

            const SizedBox(height: 32),
            const Text(
              "إحصائيات الطلبات (هذا الشهر)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // --- قسم الطلبات والرسوم البيانية ---
            StreamBuilder<OrderStats>(
              stream: controller.currentMonthOrderStatsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("حدث خطأ: ${snapshot.error}"));
                }

                final stats = snapshot.data!;

                return Column(
                  children: [
                    // بطاقة الأرباح
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.green.shade600,
                            Colors.green.shade400,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "إجمالي المبيعات المكتملة",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "${stats.totalRevenue.toStringAsFixed(2)} ريال",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "خسائر الطلبات المرفوضة: ${stats.totalRejectedAmount.toStringAsFixed(2)} ريال",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // رسم بياني لنسبة الطلبات (مكتملة vs مرفوضة)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "معدل نجاح الطلبات",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 200,
                            child: stats.totalOrders == 0
                                ? const Center(
                                    child: Text("لا توجد طلبات هذا الشهر"),
                                  )
                                : PieChart(
                                    PieChartData(
                                      sectionsSpace: 2,
                                      centerSpaceRadius: 40,
                                      sections: [
                                        PieChartSectionData(
                                          color: Colors.green,
                                          value: stats.completedOrders
                                              .toDouble(),
                                          title: '${stats.completedOrders}',
                                          radius: 50,
                                          titleStyle: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        PieChartSectionData(
                                          color: Colors.redAccent,
                                          value: stats.rejectedOrders
                                              .toDouble(),
                                          title: '${stats.rejectedOrders}',
                                          radius: 50,
                                          titleStyle: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        PieChartSectionData(
                                          color: Colors.grey.shade300,
                                          value:
                                              (stats.totalOrders -
                                                      stats.completedOrders -
                                                      stats.rejectedOrders)
                                                  .toDouble(),
                                          title: 'أخرى',
                                          radius: 40,
                                          titleStyle: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 16),
                          // مفتاح الرسم البياني
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildChartLegend(Colors.green, "مكتملة"),
                              const SizedBox(width: 16),
                              _buildChartLegend(Colors.redAccent, "مرفوضة"),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- ودجت مساعدة لبناء بطاقات الإحصائيات التي تعتمد على Stream ---
  Widget _buildStreamStatCard({
    required String title,
    required IconData icon,
    required Color color,
    required Stream<int> stream,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          const Spacer(),
          StreamBuilder<int>(
            stream: stream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                // شيمر بسيط للرقم
                return Container(
                  height: 24,
                  width: 40,
                  color: Colors.grey[200],
                );
              }
              if (snapshot.hasError) {
                return const Text("خطأ", style: TextStyle(color: Colors.red));
              }
              return Text(
                "${snapshot.data}",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
          Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        ],
      ),
    );
  }

  // ودجت مساعدة لمفتاح الرسم البياني
  Widget _buildChartLegend(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
