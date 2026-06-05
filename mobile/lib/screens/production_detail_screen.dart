import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/production.dart';
import 'add_edit_production_screen.dart';

class ProductionDetailScreen extends StatefulWidget {
  final String productionId;

  const ProductionDetailScreen({Key? key, required this.productionId})
      : super(key: key);

  @override
  _ProductionDetailScreenState createState() => _ProductionDetailScreenState();
}

class _ProductionDetailScreenState extends State<ProductionDetailScreen> {
  late Future<ProductionModel> _detailFuture;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _refreshDetails();
  }

  void _refreshDetails() {
    setState(() {
      _detailFuture = ApiService.getProductionById(widget.productionId);
    });
  }

  Future<void> _confirmDelete(ProductionModel item) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete this log for ${item.operatorName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _isDeleting = true;
      });

      try {
        await ApiService.deleteProduction(item.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Log deleted successfully.')),
          );
          Navigator.pop(context, true); // Go back and tell list to refresh
        }
      } catch (e) {
        setState(() {
          _isDeleting = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Production Log Details'),
        backgroundColor: theme.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: _isDeleting
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<ProductionModel>(
              future: _detailFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, color: theme.colorScheme.error, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            'Failed to load details',
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  );
                } else if (!snapshot.hasData) {
                  return const Center(child: Text('Log not found.'));
                }

                final item = snapshot.data!;
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Metadata Card
                            _buildMetadataCard(item, theme),
                            const SizedBox(height: 20),

                            // Dynamic Rows Section
                            Text(
                              'Production Runs',
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),
                            _buildRunsList(item.production, theme),
                            const SizedBox(height: 20),

                            // Remarks
                            if (item.remarks.isNotEmpty) ...[
                              Text(
                                'Remarks',
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: theme.cardColor,
                                  border: Border.all(color: theme.dividerColor),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  item.remarks,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],

                            // Timestamps Info
                            _buildTimestampsPanel(item, theme),
                          ],
                        ),
                      ),
                    ),
                    // Bottom actions panel
                    _buildActionsPanel(context, item, theme),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildMetadataCard(ProductionModel item, ThemeData theme) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor),
      ),
      color: theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                  radius: 24,
                  child: Icon(Icons.person, color: theme.colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.operatorName,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Shift: ${item.shift}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetaInfo('Date', item.date, Icons.calendar_today_outlined, theme),
                _buildMetaInfo('Thread Breaks', '${item.brokenThread} breaks', Icons.favorite_border, theme),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaInfo(String label, String value, IconData icon, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 16, color: theme.textTheme.bodySmall?.color?.withOpacity(0.6)),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.bodySmall?.copyWith(fontSize: 10)),
            Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        )
      ],
    );
  }

  Widget _buildRunsList(List<ProductionItem> production, ThemeData theme) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor),
      ),
      color: theme.cardColor,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: production.length + 1, // +1 for the live totals header
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index == production.length) {
            // Totals Row
            int totalStitches = production.fold(0, (sum, item) => sum + item.stitches);
            int totalFrames = production.fold(0, (sum, item) => sum + item.frames);

            return Container(
              color: theme.colorScheme.primary.withOpacity(0.04),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Text('Total Sum', style: TextStyle(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        NumberFormat.decimalPattern().format(totalStitches),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
                      ),
                      Text(
                        '$totalFrames frames',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ],
                  )
                ],
              ),
            );
          }

          final run = production[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 10,
                  backgroundColor: theme.dividerColor,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(fontSize: 10, color: theme.textTheme.bodyMedium?.color),
                  ),
                ),
                const SizedBox(width: 12),
                Text('Run #${index + 1}', style: const TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      NumberFormat.decimalPattern().format(run.stitches),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${run.frames} frames',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimestampsPanel(ProductionModel item, ThemeData theme) {
    String created = '';
    String updated = '';
    try {
      final createDate = DateTime.parse(item.createdAt).toLocal();
      final updateDate = DateTime.parse(item.updatedAt).toLocal();
      created = DateFormat('yyyy-MM-dd HH:mm').format(createDate);
      updated = DateFormat('yyyy-MM-dd HH:mm').format(updateDate);
    } catch (_) {
      created = item.createdAt;
      updated = item.updatedAt;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Created: $created', style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
          const SizedBox(height: 2),
          Text('Last Updated: $updated', style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildActionsPanel(BuildContext context, ProductionModel item, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _confirmDelete(item),
              icon: const Icon(Icons.delete, color: Colors.red),
              label: const Text('Delete Log', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddEditProductionScreen(production: item),
                  ),
                );
                if (result == true) {
                  _refreshDetails();
                }
              },
              icon: const Icon(Icons.edit),
              label: const Text('Edit Log'),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
