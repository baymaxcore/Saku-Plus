import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/budget_model.dart';
import '../../models/savings_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _formatCurrency(double value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);
    final profileViewModel = Provider.of<ProfileViewModel>(context);
    final userName = authViewModel.currentUser?.displayName ?? 'Mahasiswa';
    final userId = authViewModel.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ListView(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: const Color(0xFF4CAF50),
                    child: Text(userName.isEmpty ? 'S' : userName[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 24)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('Mahasiswa', style: TextStyle(color: Color(0xFF9E9E9E))),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));
                    },
                    icon: const Icon(Icons.edit, color: Color(0xFF4CAF50)),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Budget Bulanan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...profileViewModel.budgets.map((budget) => _buildProgressCard(context, budget, profileViewModel, userId)),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _showAddBudgetDialog(context, profileViewModel, userId),
                icon: const Icon(Icons.add, color: Color(0xFF4CAF50)),
                label: const Text('Tambah Budget', style: TextStyle(color: Color(0xFF4CAF50))),
                style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
              ),
              const SizedBox(height: 24),
              const Text('Target Tabungan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...profileViewModel.savings.map((saving) => _buildSavingCard(context, saving, profileViewModel, userId)),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _showAddSavingsDialog(context, profileViewModel, userId),
                icon: const Icon(Icons.add, color: Color(0xFF4CAF50)),
                label: const Text('Tambah Target Tabungan', style: TextStyle(color: Color(0xFF4CAF50))),
                style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                activeThumbColor: const Color(0xFF4CAF50),
                title: const Text('Notifikasi'),
                value: profileViewModel.notificationsEnabled,
                onChanged: (_) => profileViewModel.toggleNotifications(),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                tileColor: const Color(0xFFF5F5F5),
                title: const Text('Pengaturan Aplikasi'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                },
              ),
              const SizedBox(height: 24),
              if (authViewModel.currentUser != null) ...[
                TextButton(
                  onPressed: () async {
                    await authViewModel.logout();
                    if (!Navigator.of(context).mounted) return;
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                  },
                  child: const Text('Logout?', style: TextStyle(color: Color(0xFFFF5252), fontWeight: FontWeight.bold)),
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text('Anda sedang dalam mode demo. Semua data menggunakan dummy data.', style: TextStyle(color: Color(0xFF616161))),
                ),
              ],
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressCard(BuildContext context, BudgetModel budget, ProfileViewModel viewModel, String userId) {
    final progress = viewModel.budgetUsed(budget.category);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(budget.category, style: const TextStyle(fontWeight: FontWeight.bold))),
              IconButton(
                icon: const Icon(Icons.edit_rounded, size: 20, color: Color(0xFF4CAF50)),
                onPressed: () => _showEditBudgetDialog(context, viewModel, userId, budget),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress, color: const Color(0xFF4CAF50), backgroundColor: const Color(0xFFE8F5E9)),
          const SizedBox(height: 8),
          Text('${_formatCurrency(0)} / ${_formatCurrency(budget.allocated)}', style: const TextStyle(color: Color(0xFF9E9E9E))),
        ],
      ),
    );
  }

  Widget _buildSavingCard(BuildContext context, SavingsModel saving, ProfileViewModel viewModel, String userId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(saving.name, style: const TextStyle(fontWeight: FontWeight.bold))),
              IconButton(
                icon: const Icon(Icons.edit_rounded, size: 20, color: Color(0xFF4CAF50)),
                onPressed: () => _showEditSavingsDialog(context, viewModel, userId, saving),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('${(saving.progress * 100).round()}% tercapai', style: const TextStyle(color: Color(0xFF9E9E9E))),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: saving.progress, color: const Color(0xFF4CAF50), backgroundColor: const Color(0xFFE8F5E9)),
          const SizedBox(height: 8),
          Text('${_formatCurrency(saving.currentAmount)} / ${_formatCurrency(saving.targetAmount)}', style: const TextStyle(color: Color(0xFF9E9E9E))),
        ],
      ),
    );
  }

  Future<void> _showAddBudgetDialog(BuildContext context, ProfileViewModel viewModel, String userId) async {
    final categoryController = TextEditingController();
    final amountController = TextEditingController();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Tambah Budget', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Nama Kategori', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                TextField(
                  controller: categoryController,
                  decoration: InputDecoration(
                    hintText: 'Contoh: Makanan',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Jumlah Anggaran', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '0',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              onPressed: () async {
                final category = categoryController.text.trim();
                final amount = double.tryParse(amountController.text.replaceAll('.', '')) ?? 0;
                if (category.isEmpty || amount <= 0) return;
                await viewModel.addBudget(
                  userId,
                  BudgetModel(id: '', category: category, allocated: amount, createdAt: DateTime.now()),
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEditBudgetDialog(BuildContext context, ProfileViewModel viewModel, String userId, BudgetModel budget) async {
    final categoryController = TextEditingController(text: budget.category);
    final amountController = TextEditingController(text: budget.allocated.toStringAsFixed(0));

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Edit Budget', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Nama Kategori', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                TextField(
                  controller: categoryController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Jumlah Anggaran', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '0',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              onPressed: () async {
                final category = categoryController.text.trim();
                final amount = double.tryParse(amountController.text.replaceAll('.', '')) ?? 0;
                if (category.isEmpty || amount <= 0) return;
                await viewModel.updateBudget(
                  userId,
                  BudgetModel(id: budget.id, category: category, allocated: amount, createdAt: budget.createdAt),
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddSavingsDialog(BuildContext context, ProfileViewModel viewModel, String userId) async {
    final nameController = TextEditingController();
    final targetController = TextEditingController();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Tambah Target Tabungan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Nama Target', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    hintText: 'Contoh: Liburan',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Jumlah Target', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                TextField(
                  controller: targetController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '0',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              onPressed: () async {
                final name = nameController.text.trim();
                final target = double.tryParse(targetController.text.replaceAll('.', '')) ?? 0;
                if (name.isEmpty || target <= 0) return;
                await viewModel.addSavings(
                  userId,
                  SavingsModel(id: '', name: name, targetAmount: target, currentAmount: 0, createdAt: DateTime.now()),
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEditSavingsDialog(BuildContext context, ProfileViewModel viewModel, String userId, SavingsModel saving) async {
    final nameController = TextEditingController(text: saving.name);
    final targetController = TextEditingController(text: saving.targetAmount.toStringAsFixed(0));
    final currentController = TextEditingController(text: saving.currentAmount.toStringAsFixed(0));

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Edit Target Tabungan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Nama Target', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Jumlah Target', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                TextField(
                  controller: targetController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '0',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Saldo Saat Ini', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                TextField(
                  controller: currentController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '0',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              onPressed: () async {
                final name = nameController.text.trim();
                final target = double.tryParse(targetController.text.replaceAll('.', '')) ?? 0;
                final current = double.tryParse(currentController.text.replaceAll('.', '')) ?? 0;
                if (name.isEmpty || target <= 0 || current < 0) return;
                await viewModel.updateSavings(
                  userId,
                  SavingsModel(id: saving.id, name: name, targetAmount: target, currentAmount: current, createdAt: saving.createdAt),
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
