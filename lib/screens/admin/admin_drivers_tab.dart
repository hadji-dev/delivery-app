import 'package:flutter/material.dart';

import '../../services/driver_service.dart';
import '../../widgets/dialogs.dart';

// List of drivers with "add" and "remove".
class AdminDriversTab extends StatelessWidget {
  const AdminDriversTab({super.key});

  Future<void> _add(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await formDialog(context, title: 'New driver', fields: const [
      FormFieldSpec('Name'),
      FormFieldSpec('Email'),
      FormFieldSpec('Password (min. 6 characters)', isPassword: true),
    ]);
    if (result == null) return;
    final values = result.values;
    try {
      final message = await DriverService.addDriver(
          name: values[0], email: values[1], password: values[2]);
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } on AdminException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _remove(BuildContext context, DriverInfo d) async {
    final ok = await confirmDialog(context,
        title: 'Remove ${d.name}?',
        confirmText: 'Remove',
        message: '${d.email} will no longer have the driver interface.\n\n'
            'Their login still exists. To delete it completely, go to '
            'Firebase console → Authentication.');
    if (ok) await DriverService.removeDriver(d.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-driver',
        onPressed: () => _add(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Driver'),
      ),
      body: StreamBuilder<List<DriverInfo>>(
        stream: DriverService.all(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final drivers = snap.data!;
          if (drivers.isEmpty) {
            return const Center(
                child: Text('No drivers yet.\nAdd one with the + button.',
                    textAlign: TextAlign.center));
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: drivers.length,
            itemBuilder: (context, i) {
              final d = drivers[i];
              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  leading: const CircleAvatar(
                      child: Icon(Icons.delivery_dining)),
                  title: Text(d.name),
                  subtitle: Text(d.email),
                  trailing: IconButton(
                    tooltip: 'Remove driver',
                    icon: const Icon(Icons.person_remove, color: Colors.red),
                    onPressed: () => _remove(context, d),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
