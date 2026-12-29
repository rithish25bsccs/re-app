import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/operations_models.dart';
import '../../models/project_models.dart';
import '../../services/database_service.dart';
import '../../widgets/app_cards.dart';
import '../../widgets/app_inputs.dart';
import '../../widgets/app_states.dart';

class MaterialsTab extends StatefulWidget {
  final Project project;
  final DatabaseService db;

  const MaterialsTab({super.key, required this.project, required this.db});

  @override
  State<MaterialsTab> createState() => _MaterialsTabState();
}

class _MaterialsTabState extends State<MaterialsTab> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showMaterialDialog({MaterialItem? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'Cement');
    final unitCtrl = TextEditingController(text: existing?.unit ?? 'bags');
    final qtyCtrl = TextEditingController(text: existing?.availableQuantity.toString() ?? '0');
    final minCtrl = TextEditingController(text: existing?.minStockLevel.toString() ?? '10');
    final supCtrl = TextEditingController(text: existing?.supplier ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Material' : 'Edit Material'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(controller: nameCtrl, label: 'Material Name'),
              const SizedBox(height: 10),
              AppTextField(controller: catCtrl, label: 'Category (Cement, Steel, Sand...)'),
              const SizedBox(height: 10),
              AppTextField(controller: unitCtrl, label: 'Unit (bags, tons, m3)'),
              const SizedBox(height: 10),
              AppTextField(
                controller: qtyCtrl,
                label: 'Available Quantity',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: minCtrl,
                label: 'Minimum Stock Level',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              AppTextField(controller: supCtrl, label: 'Supplier'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final qty = double.tryParse(qtyCtrl.text.trim()) ?? -1;
              final min = double.tryParse(minCtrl.text.trim()) ?? 0;
              if (nameCtrl.text.trim().isEmpty || qty < 0) return;

              final now = DateTime.now();
              if (existing == null) {
                widget.db.materials.add(
                  MaterialItem(
                    id: 'mat_${now.millisecondsSinceEpoch}',
                    projectId: widget.project.id,
                    name: nameCtrl.text.trim(),
                    category: catCtrl.text.trim().isEmpty ? 'General' : catCtrl.text.trim(),
                    unit: unitCtrl.text.trim().isEmpty ? 'units' : unitCtrl.text.trim(),
                    availableQuantity: qty,
                    minStockLevel: min < 0 ? 0 : min,
                    supplier: supCtrl.text.trim(),
                    updatedAt: now,
                  ),
                );
              } else {
                final idx = widget.db.materials.indexWhere((m) => m.id == existing.id);
                if (idx != -1) {
                  widget.db.materials[idx] = existing.copyWith(
                    availableQuantity: qty,
                    minStockLevel: min < 0 ? 0 : min,
                    supplier: supCtrl.text.trim(),
                  );
                }
              }
              await widget.db.persist();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(existing == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _recordUsage(MaterialItem item) async {
    final qtyCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Record Usage: ${item.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Available: ${item.availableQuantity} ${item.unit}'),
            const SizedBox(height: 10),
            AppTextField(
              controller: qtyCtrl,
              label: 'Quantity Used (${item.unit})',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            AppTextField(controller: descCtrl, label: 'Usage Description'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final used = double.tryParse(qtyCtrl.text.trim()) ?? 0;
              if (used <= 0 || used > item.availableQuantity) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Enter a valid quantity within available stock.')),
                );
                return;
              }
              final now = DateTime.now();
              final updatedQty = item.availableQuantity - used;
              final idx = widget.db.materials.indexWhere((m) => m.id == item.id);
              if (idx != -1) {
                widget.db.materials[idx] = item.copyWith(availableQuantity: updatedQty);
              }
              widget.db.materialUsages.insert(
                0,
                MaterialUsage(
                  id: 'use_${now.millisecondsSinceEpoch}',
                  projectId: widget.project.id,
                  materialId: item.id,
                  quantityUsed: used,
                  dateKey: DateFormat('yyyy-MM-dd').format(now),
                  description: descCtrl.text.trim(),
                  createdAt: now,
                ),
              );
              if (updatedQty <= item.minStockLevel) {
                widget.db.addNotification(
                  'Low Stock Alert',
                  '${item.name} is down to $updatedQty ${item.unit} in ${widget.project.name}.',
                  category: 'material',
                );
              }
              await widget.db.persist();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Record'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchCtrl.text.trim().toLowerCase();
    final items = widget.db.materials
        .where((m) =>
            m.projectId == widget.project.id &&
            (query.isEmpty || m.name.toLowerCase().contains(query) || m.category.toLowerCase().contains(query)))
        .toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMaterialDialog(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppSearchField(
              controller: _searchCtrl,
              hint: 'Search materials...',
              onChanged: (_) => setState(() {}),
              onClear: () => setState(() {}),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'No materials recorded',
                    subtitle: 'Tap + to add cement, steel, sand, or other materials.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final m = items[index];
                      return AppCard(
                        onTap: () => _showMaterialDialog(existing: m),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    m.name,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                  ),
                                ),
                                StatusBadge(
                                  label: m.isLowStock ? 'Low Stock' : 'In Stock',
                                  color: m.isLowStock ? AppColors.warning : AppColors.success,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('${m.category} • Available: ${m.availableQuantity} ${m.unit} (Min: ${m.minStockLevel})'),
                            if (m.supplier.isNotEmpty) Text('Supplier: ${m.supplier}'),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                onPressed: () => _recordUsage(m),
                                icon: const Icon(Icons.remove_circle_outline, size: 18),
                                label: const Text('Record Usage'),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
