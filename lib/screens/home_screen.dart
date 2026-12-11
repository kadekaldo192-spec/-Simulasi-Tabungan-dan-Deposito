import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/simulation.dart';
import '../providers/simulation_provider.dart';
import '../widgets/simulation_card.dart';
import '../widgets/state_views.dart';
import 'compare_screen.dart';
import 'detail_screen.dart';
import 'form_screen.dart';
import 'target_screen.dart';

/// Layar 1: daftar simulasi tersimpan.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _delete(BuildContext context, Simulasi sim) async {
    final provider = context.read<SimulationProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final index = await provider.remove(sim.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${sim.name}" dihapus'),
          action: SnackBarAction(
            label: 'Batalkan',
            onPressed: () => provider.restore(sim, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SimulationProvider>();
    final selectedCount = provider.compareIds.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulasi Tabungan'),
        actions: [
          IconButton(
            tooltip: 'Hitung waktu mencapai target',
            icon: const Icon(Icons.flag_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const TargetScreen()),
            ),
          ),
          if (selectedCount >= 2)
            IconButton(
              tooltip: 'Bandingkan',
              icon: Badge(
                label: Text('$selectedCount'),
                child: const Icon(Icons.compare_arrows),
              ),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CompareScreen()),
              ),
            ),
        ],
      ),
      body: switch (provider.status) {
        LoadStatus.loading => const LoadingView(),
        LoadStatus.error => ErrorView(message: provider.errorMessage, onRetry: provider.load),
        LoadStatus.ready => provider.items.isEmpty
            ? const EmptyView(
                message: 'Belum ada simulasi.\nTekan "Simulasi Baru" untuk mulai.',
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text(
                      'Centang 2-${SimulationProvider.maxCompare} simulasi untuk dibandingkan. '
                      'Geser ke kiri untuk menghapus.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      itemCount: provider.items.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final sim = provider.items[index];
                        return Dismissible(
                          key: ValueKey(sim.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Theme.of(context).colorScheme.errorContainer,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: const Icon(Icons.delete),
                          ),
                          onDismissed: (_) => _delete(context, sim),
                          child: SimulationCard(
                            simulation: sim,
                            selected: provider.compareIds.contains(sim.id),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => DetailScreen(simulationId: sim.id),
                              ),
                            ),
                            onCompareChanged: (_) {
                              final ok = provider.toggleCompare(sim.id);
                              if (!ok) {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Maksimal ${SimulationProvider.maxCompare} simulasi untuk dibandingkan',
                                      ),
                                    ),
                                  );
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      },
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const FormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Simulasi Baru'),
      ),
    );
  }
}
