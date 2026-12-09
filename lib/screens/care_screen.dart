import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/care.dart';
import '../models/plant.dart';
import '../providers/plant_provider.dart';

class CareScreen extends StatefulWidget {
  const CareScreen({super.key});

  @override
  State<CareScreen> createState() => _CareScreenState();
}

class _CareScreenState extends State<CareScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlantProvider>().loadCares();
    });
  }

  void showAddCareDialog() {
    final provider = context.read<PlantProvider>();
    final noteController = TextEditingController();

    Plant? selectedPlant;
    String selectedActivity = 'Penyiraman';

    final activities = [
      'Penyiraman',
      'Pemupukan',
      'Pemangkasan',
      'Penggantian pot',
      'Pembersihan daun',
      'Lainnya',
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Riwayat 🌱'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<Plant>(
                      initialValue: selectedPlant,
                      decoration: const InputDecoration(
                        labelText: 'Pilih tanaman',
                        border: OutlineInputBorder(),
                      ),
                      items: provider.plants.map((plant) {
                        return DropdownMenuItem<Plant>(
                          value: plant,
                          child: Text(plant.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedPlant = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedActivity,
                      decoration: const InputDecoration(
                        labelText: 'Aktivitas',
                        border: OutlineInputBorder(),
                      ),
                      items: activities.map((activity) {
                        return DropdownMenuItem<String>(
                          value: activity,
                          child: Text(activity),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedActivity = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: noteController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Catatan',
                        hintText: 'Tambahkan catatan perawatan...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (selectedPlant == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pilih tanaman terlebih dahulu!'),
                        ),
                      );
                      return;
                    }

                    final now = DateTime.now();
                    final date =
                        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

                    final care = Care(
                      plantId: selectedPlant!.id!,
                      plantName: selectedPlant!.name,
                      activity: selectedActivity,
                      date: date,
                      note: noteController.text.trim(),
                    );

                    await provider.addCare(care);

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> deleteCare(int id) async {
    await context.read<PlantProvider>().deleteCare(id);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlantProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6EF),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Riwayat Perawatan 🌿',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Catat semua aktivitas perawatan tanamanmu.'),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: provider.plants.isEmpty ? null : showAddCareDialog,
            icon: const Icon(Icons.add),
            label: const Text('Tambah Riwayat'),
          ),
          const SizedBox(height: 20),
          if (provider.plants.isEmpty)
            const Center(
              child: Text(
                'Tambahkan tanaman terlebih dahulu sebelum mencatat riwayat.',
                textAlign: TextAlign.center,
              ),
            )
          else if (provider.cares.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Belum ada riwayat perawatan.'),
              ),
            )
          else
            ...provider.cares.map(
              (care) => Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFDCE8D8),
                    child: Icon(Icons.eco, color: Color(0xFF789477)),
                  ),
                  title: Text(
                    care.plantName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${care.activity}\n'
                    'Tanggal: ${care.date}\n'
                    'Catatan: ${care.note}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => deleteCare(care.id!),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
