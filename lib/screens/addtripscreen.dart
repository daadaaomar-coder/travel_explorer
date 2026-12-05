import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/trip.dart';
import '../providers/tripsprov.dart';

class AddTripScreen extends StatefulWidget {
  const AddTripScreen({super.key, required this.destination});

  final String destination;

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  DateTimeRange? _dates;
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _dates = picked);
    }
  }

  void _save() {
    if (_dates == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose your dates')),
      );
      return;
    }
    context.read<TripsProvider>().addTrip(
          Trip(
            destination: widget.destination,
            startDate: _dates!.start,
            endDate: _dates!.end,
            notes: _notesController.text,
          ),
        );
    Navigator.of(context).pop();
  }

  String _format(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Trip to ${widget.destination}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.date_range),
              label: Text(
                _dates == null
                    ? 'Choose dates'
                    : '${_format(_dates!.start)} → ${_format(_dates!.end)}',
              ),
              onPressed: _pickDates,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Save trip'),
            ),
          ],
        ),
      ),
    );
  }
}