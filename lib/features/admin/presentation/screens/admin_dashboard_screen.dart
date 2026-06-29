import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_styles.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final List<Map<String, String>> _reports = [
    {
      'id': 'report_001',
      'username': 'spammer_bob',
      'reason': 'Violated community spam guidelines by posting duplicate links.',
      'postType': 'Photo Post',
    },
    {
      'id': 'report_002',
      'username': 'toxic_tom',
      'reason': 'Harassment / abusive language in comments thread.',
      'postType': 'User Profile',
    },
  ];

  void _onModerateAction(String reportId, String action) {
    setState(() {
      _reports.removeWhere((r) => r['id'] == reportId);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Moderation action "$action" successfully applied.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Console', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: AppStyles.paddingMD,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Stats Counter Grid layout
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _buildStatCard('Active Users', '124,892', Colors.blue),
                _buildStatCard('Total Posts', '1,421,080', Colors.purple),
                _buildStatCard('Reels Streams', '892,104', Colors.pink),
                _buildStatCard('Open Reports', '${_reports.length}', Colors.orange),
              ],
            ),

            const SizedBox(height: 28),

            // 2. Bar Chart simulation block
            const Text('Vibe Engagement Trend', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            _buildEngagementChart(isDark),

            const SizedBox(height: 28),

            // 3. Reported moderation queue list
            const Text('Moderation Flag Queue', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            if (_reports.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: Center(child: Text('All clean! No open moderation reports.')),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _reports.length,
                itemBuilder: (context, idx) {
                  final report = _reports[idx];
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: AppStyles.glassCard(
                      padding: AppStyles.paddingMD,
                      radius: AppStyles.radiusSM,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Reported User: @${report['username']}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  report['postType']!,
                                  style: const TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            report['reason']!,
                            style: const TextStyle(fontSize: 12, color: Colors.white70),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              OutlinedButton(
                                onPressed: () => _onModerateAction(report['id']!, 'Dismiss'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppStyles.radiusXS)),
                                ),
                                child: const Text('Dismiss', style: TextStyle(fontSize: 12)),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () => _onModerateAction(report['id']!, 'Ban'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppStyles.radiusXS)),
                                ),
                                child: const Text('Ban User', style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String count, Color color) {
    return AppStyles.glassCard(
      padding: AppStyles.paddingSM,
      radius: AppStyles.radiusSM,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 6),
          Text(
            count,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildEngagementChart(bool isDark) {
    // Render custom bar charts using simple widgets
    final heights = [40.0, 70.0, 50.0, 90.0, 60.0, 110.0, 80.0];
    final labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return AppStyles.glassCard(
      padding: AppStyles.paddingSM,
      radius: AppStyles.radiusSM,
      child: Column(
        children: [
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(heights.length, (idx) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 14,
                      height: heights[idx],
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(labels[idx], style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
