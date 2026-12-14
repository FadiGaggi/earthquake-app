import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';

import 'providers/app_data_provider.dart';
import 'utils/helper_functions.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<AppDataProvider>(
        builder: (context, provider, child) {
          final start = DateTime.parse(provider.startTime);
          final end = DateTime.parse(provider.endTime);
          return ListView(
            padding: const EdgeInsets.all(8),
            children: [
              Text('Time Settings', style: titleStyle),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Start Time'),
                      subtitle: Text(provider.startTime),
                      trailing: IconButton(
                        tooltip: 'Pick start date',
                        icon: const Icon(Icons.calendar_month),
                        onPressed: () async {
                          // The start can not be after the end.
                          final date = await _selectDate(
                            context,
                            initial: start,
                            first: DateTime(2000),
                            last: end,
                          );
                          if (date != null) provider.setStartTime(date);
                        },
                      ),
                    ),
                    ListTile(
                      title: const Text('End Time'),
                      subtitle: Text(provider.endTime),
                      trailing: IconButton(
                        tooltip: 'Pick end date',
                        icon: const Icon(Icons.calendar_month),
                        onPressed: () async {
                          final date = await _selectDate(
                            context,
                            initial: end,
                            first: start,
                            last: DateTime.now(),
                          );
                          if (date != null) provider.setEndTime(date);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  provider.getEarthquakeData();
                  showMessage(context, 'Times are updated');
                },
                child: const Text('Update Time Changes'),
              ),
              const SizedBox(height: 16),
              Text('Location Settings', style: titleStyle),
              Card(
                child: SwitchListTile(
                  title: Text(provider.currentCity ?? 'Use my location'),
                  subtitle: const Text('Only earthquakes within 300 km'),
                  value: provider.shouldUseLocation,
                  onChanged: (value) async {
                    EasyLoading.show(status: 'Please wait...');
                    final error = await provider.setUseLocation(value);
                    EasyLoading.dismiss();
                    if (error != null && context.mounted) {
                      showMessage(context, error);
                    }
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Returns the picked date as yyyy-MM-dd, or null when cancelled.
  Future<String?> _selectDate(
    BuildContext context, {
    required DateTime initial,
    required DateTime first,
    required DateTime last,
  }) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    return date == null
        ? null
        : getFormattedDateTime(date.millisecondsSinceEpoch);
  }
}
