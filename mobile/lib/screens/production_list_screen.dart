import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/production.dart';
import 'production_detail_screen.dart';
import 'add_edit_production_screen.dart';

class ProductionListScreen extends StatefulWidget {
  const ProductionListScreen({Key? key}) : super(key: key);

  @override
  _ProductionListScreenState createState() => _ProductionListScreenState();
}

class _ProductionListScreenState extends State<ProductionListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedShift = '';
  String _selectedDate = '';

  int _currentPage = 1;
  int _totalPages = 1;
  int _totalCount = 0;
  bool _isLoading = false;
  List<ProductionModel> _items = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final data = await ApiService.getProductions(
        page: _currentPage,
        limit: 10,
        operatorName: _searchController.text,
        shift: _selectedShift == 'All' ? '' : _selectedShift,
        date: _selectedDate,
      );

      setState(() {
        _items = data['items'] as List<ProductionModel>;
        _totalPages = data['total_pages'] as int;
        _totalCount = data['total_count'] as int;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load logs: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedShift = '';
      _selectedDate = '';
      _currentPage = 1;
    });
    _fetchData();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateFormat('yyyy-MM-dd').format(picked);
        _currentPage = 1;
      });
      _fetchData();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          // Filter Panel Section
          _buildFilterPanel(context, theme),
          const Divider(height: 1),

          // Total count label
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Found $_totalCount logs',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
                if (_searchController.text.isNotEmpty || _selectedShift.isNotEmpty || _selectedDate.isNotEmpty)
                  GestureDetector(
                    onTap: _resetFilters,
                    child: Text(
                      'Clear Filters',
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ListView of items
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inventory_2_outlined, color: theme.dividerColor, size: 64),
                            const SizedBox(height: 12),
                            const Text(
                              'No logs found.',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchData,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: _items.length,
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            return _buildLogCard(context, item, theme);
                          },
                        ),
                      ),
          ),

          // Pagination Controls
          if (_totalPages > 1 && !_isLoading) _buildPaginationPanel(theme),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditProductionScreen(),
            ),
          );
          if (result == true) {
            _fetchData();
          }
        },
        tooltip: 'Add Production Log',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterPanel(BuildContext context, ThemeData theme) {
    return Container(
      color: theme.cardColor,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              // Search Input
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search Operator...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onSubmitted: (_) {
                    setState(() {
                      _currentPage = 1;
                    });
                    _fetchData();
                  },
                ),
              ),
              const SizedBox(width: 8),
              // Shift Select Dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.dividerColor),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedShift.isEmpty ? null : _selectedShift,
                    hint: const Text('Shift', style: TextStyle(fontSize: 14)),
                    items: ['All', 'Day', 'Night'].map((shift) {
                      return DropdownMenuItem<String>(
                        value: shift,
                        child: Text(shift, style: const TextStyle(fontSize: 14)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedShift = val ?? '';
                        _currentPage = 1;
                      });
                      _fetchData();
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // Date Filter Button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _selectDate(context),
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text(
                    _selectedDate.isEmpty ? 'Filter Date' : _selectedDate,
                    style: const TextStyle(fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              if (_selectedDate.isNotEmpty) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _selectedDate = '';
                    });
                    _fetchData();
                  },
                  icon: const Icon(Icons.clear, size: 20),
                  tooltip: 'Clear Date Filter',
                )
              ]
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogCard(BuildContext context, ProductionModel item, ThemeData theme) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductionDetailScreen(productionId: item.id),
            ),
          );
          if (result == true) {
            _fetchData();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Operator and Date row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.operatorName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    item.date,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Shift and Broken Threads row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.shift,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.favorite, size: 14, color: Colors.rose),
                  const SizedBox(width: 4),
                  Text(
                    '${item.brokenThread} Thread Breaks',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              const Divider(height: 24),
              // Stitches & Frames row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Stitches',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        NumberFormat.decimalPattern().format(item.totalStitches),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Total Frames',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        NumberFormat.decimalPattern().format(item.totalFrames),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaginationPanel(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: theme.cardColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          OutlinedButton(
            onPressed: _currentPage > 1
                ? () {
                    setState(() {
                      _currentPage--;
                    });
                    _fetchData();
                  }
                : null,
            child: const Text('Previous'),
          ),
          Text(
            'Page $_currentPage of $_totalPages',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          OutlinedButton(
            onPressed: _currentPage < _totalPages
                ? () {
                    setState(() {
                      _currentPage++;
                    });
                    _fetchData();
                  }
                : null,
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }
}
