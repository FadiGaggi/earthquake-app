import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_data_provider.dart';
import '../settings_page.dart';
import '../utils/helper_functions.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Earthquake App'),
        actions: [
          IconButton(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort),
            onPressed: () => _showSortingDialog(context),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<AppDataProvider>(
          builder: (context, provider, child) {
            if (provider.errorMessage != null) {
              return _ErrorView(provider: provider);
            }
            if (provider.isLoading || !provider.hasDataLoaded) {
              return const Center(child: Text('Please wait...'));
            }
            return _EarthquakeList(provider: provider);
          },
        ),
      ),
    );
  }

  void _showSortingDialog(BuildContext context) {
    const options = {
      'magnitude': 'Magnitude-Desc',
      'magnitude-asc': 'Magnitude-Asc',
      'time': 'Time-Desc',
      'time-asc': 'Time-Asc',
    };
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sort by'),
        content: Consumer<AppDataProvider>(
          builder: (context, provider, child) => RadioGroup<String>(
            groupValue: provider.orderBy,
            onChanged: (value) => provider.setOrder(value!),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final option in options.entries)
                  RadioListTile<String>(
                    value: option.key,
                    title: Text(option.value),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _EarthquakeList extends StatelessWidget {
  const _EarthquakeList({required this.provider});

  final AppDataProvider provider;

  @override
  Widget build(BuildContext context) {
    final features = provider.earthquakeModel!.features ?? [];
    final area = provider.shouldUseLocation
        ? '${provider.maxRadiusKm.round()} km around '
              '${provider.currentCity ?? 'you'}'
        : 'Worldwide';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            '${provider.startTime} to ${provider.endTime} · $area · '
            '${features.length} records',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: features.isEmpty
              ? const Center(child: Text('No records found'))
              : ListView.builder(
                  itemCount: features.length,
                  itemBuilder: (context, index) {
                    final data = features[index].properties!;
                    return ListTile(
                      title: Text(data.place ?? data.title ?? 'Unknown'),
                      subtitle: Text(
                        data.time == null
                            ? 'Unknown time'
                            : getFormattedDateTime(
                                data.time!,
                                'EEE MMM dd yyyy hh:mm a',
                              ),
                      ),
                      trailing: Chip(
                        avatar: data.alert == null
                            ? null
                            : CircleAvatar(
                                backgroundColor: provider.getAlertColor(
                                  data.alert!,
                                ),
                              ),
                        label: Text('${data.mag ?? '–'}'),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.provider});

  final AppDataProvider provider;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(provider.errorMessage!, textAlign: TextAlign.center),
          ),
          FilledButton(
            onPressed: provider.getEarthquakeData,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
