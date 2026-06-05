import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/production.dart';
import '../models/worker.dart';

class AddEditProductionScreen extends StatefulWidget {
  final ProductionModel? production;

  const AddEditProductionScreen({Key? key, this.production}) : super(key: key);

  @override
  _AddEditProductionScreenState createState() => _AddEditProductionScreenState();
}

class _AddEditProductionScreenState extends State<AddEditProductionScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _selectedDate;
  String? _selectedOperator;
  String _selectedShift = 'Day';
  final TextEditingController _brokenThreadController = TextEditingController(text: '0');
  final TextEditingController _remarksController = TextEditingController();

  List<WorkerModel> _workers = [];
  bool _isLoadingWorkers = false;
  bool _isSaving = false;

  // Track dynamic rows inputs
  final List<TextEditingController> _stitchControllers = [];
  final List<TextEditingController> _frameControllers = [];

  // Live totals
  int _liveTotalStitches = 0;
  int _liveTotalFrames = 0;

  bool get _isEditMode => widget.production != null;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _fetchWorkers();

    if (_isEditMode) {
      final p = widget.production!;
      _selectedDate = p.date;
      _selectedOperator = p.operatorName;
      _selectedShift = p.shift;
      _brokenThreadController.text = p.brokenThread.toString();
      _remarksController.text = p.remarks;

      for (var item in p.production) {
        _addRow(item.stitches, item.frames);
      }
    } else {
      // Add one default empty row in create mode
      _addRow(0, 0);
    }
  }

  Future<void> _fetchWorkers() async {
    setState(() {
      _isLoadingWorkers = true;
    });

    try {
      final list = await ApiService.getWorkers();
      setState(() {
        _workers = list;
        _isLoadingWorkers = false;

        // Verify if selected operator exists in current workers list, otherwise clear it
        if (_selectedOperator != null && !list.any((w) => w.name == _selectedOperator)) {
          _selectedOperator = null;
        }
      });
    } catch (e) {
      setState(() {
        _isLoadingWorkers = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load operators: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _addRow(int stitches, int frames) {
    final stitchCtrl = TextEditingController(text: stitches > 0 ? stitches.toString() : '');
    final frameCtrl = TextEditingController(text: frames > 0 ? frames.toString() : '');

    stitchCtrl.addListener(_recalculateLiveTotals);
    frameCtrl.addListener(_recalculateLiveTotals);

    setState(() {
      _stitchControllers.add(stitchCtrl);
      _frameControllers.add(frameCtrl);
    });

    _recalculateLiveTotals();
  }

  void _removeRow(int index) {
    if (_stitchControllers.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one production run is required.')),
      );
      return;
    }

    final stitchCtrl = _stitchControllers[index];
    final frameCtrl = _frameControllers[index];

    stitchCtrl.removeListener(_recalculateLiveTotals);
    frameCtrl.removeListener(_recalculateLiveTotals);

    stitchCtrl.dispose();
    frameCtrl.dispose();

    setState(() {
      _stitchControllers.removeAt(index);
      _frameControllers.removeAt(index);
    });

    _recalculateLiveTotals();
  }

  void _recalculateLiveTotals() {
    int sumStitches = 0;
    int sumFrames = 0;

    for (int i = 0; i < _stitchControllers.length; i++) {
      sumStitches += int.tryParse(_stitchControllers[i].text) ?? 0;
      sumFrames += int.tryParse(_frameControllers[i].text) ?? 0;
    }

    setState(() {
      _liveTotalStitches = sumStitches;
      _liveTotalFrames = sumFrames;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _isEditMode
          ? DateTime.tryParse(widget.production!.date) ?? DateTime.now()
          : DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedOperator == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an operator.'), backgroundColor: Colors.red),
      );
      return;
    }

    // Build the production runs items list
    List<ProductionItem> items = [];
    for (int i = 0; i < _stitchControllers.length; i++) {
      int stitches = int.tryParse(_stitchControllers[i].text) ?? 0;
      int frames = int.tryParse(_frameControllers[i].text) ?? 0;

      if (stitches <= 0 || frames <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Run #${i + 1} must have stitches and frames greater than 0.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      items.add(ProductionItem(stitches: stitches, frames: frames));
    }

    setState(() {
      _isSaving = true;
    });

    final payload = ProductionModel(
      id: _isEditMode ? widget.production!.id : '',
      date: _selectedDate,
      operatorName: _selectedOperator!,
      shift: _selectedShift,
      brokenThread: int.tryParse(_brokenThreadController.text) ?? 0,
      production: items,
      totalStitches: _liveTotalStitches,
      totalFrames: _liveTotalFrames,
      remarks: _remarksController.text,
      createdAt: '',
      updatedAt: '',
    );

    try {
      if (_isEditMode) {
        await ApiService.updateProduction(widget.production!.id, payload);
      } else {
        await ApiService.createProduction(payload);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEditMode ? 'Log updated successfully.' : 'Log added successfully.')),
        );
        Navigator.pop(context, true); // Return to previous page and request refresh
      }
    } catch (e) {
      setState(() {
        _isSaving = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  void dispose() {
    for (var ctrl in _stitchControllers) {
      ctrl.dispose();
    }
    for (var ctrl in _frameControllers) {
      ctrl.dispose();
    }
    _brokenThreadController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Production Log' : 'Add Production Log'),
        backgroundColor: theme.cardColor,
        elevation: 0,
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Form fields card
                    _buildGeneralInfoCard(context, theme),
                    const SizedBox(height: 20),

                    // Production runs sub-form
                    _buildRunsHeader(theme),
                    const SizedBox(height: 8),
                    _buildRunsSubForm(theme),
                    const SizedBox(height: 24),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(
                          _isEditMode ? 'Update Log' : 'Save Log',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGeneralInfoCard(BuildContext context, ThemeData theme) {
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
            // Date Picker Row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectDate(context),
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                      'Date: $_selectedDate',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Operator Select Dropdown
            _isLoadingWorkers
                ? const LinearProgressIndicator()
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.dividerColor),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: _selectedOperator,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        labelText: 'Operator / Worker',
                      ),
                      items: _workers.map((w) {
                        return DropdownMenuItem<String>(
                          value: w.name,
                          child: Text(w.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedOperator = val;
                        });
                      },
                    ),
                  ),
            const SizedBox(height: 16),
            Row(
              children: [
                // Shift Dropdown
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.dividerColor),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: _selectedShift,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        labelText: 'Shift',
                      ),
                      items: ['Day', 'Night'].map((shift) {
                        return DropdownMenuItem<String>(
                          value: shift,
                          child: Text(shift),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedShift = val ?? 'Day';
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Thread Breaks Number Field
                Expanded(
                  child: TextFormField(
                    controller: _brokenThreadController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Thread Breaks',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Required';
                      if (int.tryParse(val) == null || int.parse(val) < 0) return 'Invalid';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Remarks Input Field
            TextFormField(
              controller: _remarksController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Remarks (Optional)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRunsHeader(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Production Runs',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        TextButton.icon(
          onPressed: () => _addRow(0, 0),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Run', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildRunsSubForm(ThemeData theme) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor),
      ),
      color: theme.cardColor,
      child: Column(
        children: [
          // List of current runs
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _stitchControllers.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Index avatar
                    Padding(
                      padding: const EdgeInsets.only(top: 14.0),
                      child: CircleAvatar(
                        radius: 10,
                        backgroundColor: theme.dividerColor,
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(fontSize: 10, color: theme.textTheme.bodyMedium?.color),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Stitches Input
                    Expanded(
                      flex: 4,
                      child: TextFormField(
                        controller: _stitchControllers[index],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Stitches',
                          hintText: 'e.g. 5000',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Required';
                          final num = int.tryParse(val);
                          if (num == null || num <= 0) return 'Must be > 0';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Frames Input
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _frameControllers[index],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Frames',
                          hintText: 'e.g. 10',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Required';
                          final num = int.tryParse(val);
                          if (num == null || num <= 0) return 'Must be > 0';
                          return null;
                        },
                      ),
                    ),
                    // Remove Button
                    IconButton(
                      padding: const EdgeInsets.only(top: 8),
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                      onPressed: () => _removeRow(index),
                    ),
                  ],
                ),
              );
            },
          ),
          // Divider
          const Divider(height: 1),
          // Live Totals Footer
          Container(
            color: theme.colorScheme.primary.withOpacity(0.04),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Text(
                  'Live Totals',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      NumberFormat.decimalPattern().format(_liveTotalStitches),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.indigo),
                    ),
                    Text(
                      '$_liveTotalFrames frames',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
