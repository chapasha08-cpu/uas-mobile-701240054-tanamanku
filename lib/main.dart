import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/plant.dart';
import 'providers/plant_provider.dart';
import 'screens/care_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => PlantProvider()..loadPlants(),
      child: const TanamankuApp(),
    ),
  );
}

const sage = Color(0xFF789477);
const cream = Color(0xFFF7F6EF);

class TanamankuApp extends StatelessWidget {
  const TanamankuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tanamanku',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: sage),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  String search = '';

  void plantForm({Plant? plant}) {
    final name = TextEditingController(text: plant?.name ?? '');
    final type = TextEditingController(text: plant?.type ?? '');
    final water = TextEditingController(text: plant?.water ?? '');
    final note = TextEditingController(text: plant?.note ?? '');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(plant == null ? 'Tambah Tanaman 🌱' : 'Edit Tanaman'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              field(name, 'Nama tanaman'),
              field(type, 'Jenis tanaman'),
              field(water, 'Jadwal penyiraman'),
              field(note, 'Catatan perawatan'),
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
              if (name.text.trim().isEmpty || type.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nama dan jenis wajib diisi!')),
                );
                return;
              }

              final data = Plant(
                id: plant?.id,
                name: name.text.trim(),
                type: type.text.trim(),
                water: water.text.trim(),
                note: note.text.trim(),
              );

              final provider = context.read<PlantProvider>();

              if (plant == null) {
                await provider.addPlant(data);
              } else {
                await provider.editPlant(data);
              }

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Widget field(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  void deletePlant(Plant plant) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Tanaman?'),
        content: Text('Hapus ${plant.name} dari koleksi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              await context.read<PlantProvider>().removePlant(plant.id!);

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlantProvider>();

    final filtered = provider.plants.where((plant) {
      return plant.name.toLowerCase().contains(search.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tanamanku 🌱',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: cream,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
          ? Center(child: Text(provider.error!))
          : selectedIndex == 3
          ? const CareScreen()
          : selectedIndex == 2
          ? schedulePage(provider.plants)
          : selectedIndex == 1
          ? collectionPage(filtered)
          : homePage(provider.plants),
      floatingActionButton: selectedIndex == 2 || selectedIndex == 3
          ? null
          : FloatingActionButton(
              backgroundColor: sage,
              foregroundColor: Colors.white,
              onPressed: () => plantForm(),
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_florist_outlined),
            label: 'Koleksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Jadwal',
          ),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
        ],
      ),
    );
  }

  Widget homePage(List<Plant> plants) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Halo, Pecinta Tanaman! 🌿',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text('Yuk, rawat tanamanmu agar tetap sehat dan subur.'),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFFDCE8D8),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            'Total koleksi tanaman: ${plants.length} 🌱',
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'Tanaman Saya',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (plants.isEmpty)
          const Text('Belum ada tanaman. Tekan + untuk menambahkan.')
        else
          ...plants.map((plant) => plantCard(plant)),
      ],
    );
  }

  Widget collectionPage(List<Plant> plants) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Koleksi Tanaman 🌱',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        TextField(
          onChanged: (value) => setState(() => search = value),
          decoration: InputDecoration(
            hintText: 'Cari nama tanaman...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 15),
        if (plants.isEmpty)
          const Text('Tanaman tidak ditemukan atau belum ditambahkan.')
        else
          ...plants.map((plant) => plantCard(plant)),
      ],
    );
  }

  Widget plantCard(Plant plant) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFDCE8D8),
          child: Icon(Icons.eco, color: sage),
        ),
        title: Text(
          plant.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${plant.type}\n💧 ${plant.water}'),
        isThreeLine: true,
        onTap: () {
          showDialog(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(plant.name),
              content: Text(
                'Jenis: ${plant.type}\n'
                'Penyiraman: ${plant.water}\n'
                'Catatan: ${plant.note}',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    plantForm(plant: plant);
                  },
                  child: const Text('Edit'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          );
        },
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => deletePlant(plant),
        ),
      ),
    );
  }

  Widget schedulePage(List<Plant> plants) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Jadwal Perawatan 🗓️',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text('Daftar jadwal penyiraman tanamanmu.'),
        const SizedBox(height: 15),
        if (plants.isEmpty)
          const Text('Belum ada jadwal perawatan.')
        else
          ...plants.map(
            (plant) => Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.water_drop, color: Colors.blue),
                title: Text(plant.name),
                subtitle: Text('Penyiraman: ${plant.water}'),
              ),
            ),
          ),
      ],
    );
  }
}
