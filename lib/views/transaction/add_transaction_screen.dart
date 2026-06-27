import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/wallet_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/transaction_viewmodel.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  @override
  void initState() {
    super.initState();
    // Reset setiap kali screen dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TransactionViewModel>(context, listen: false).reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final transactionViewModel = Provider.of<TransactionViewModel>(context);
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final userId = authViewModel.currentUser?.uid ?? '';

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ListView(
            children: [
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => transactionViewModel.updateType('expense'),
                        child: Container(
                          decoration: BoxDecoration(
                            color:
                                transactionViewModel.transactionType ==
                                    'expense'
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              bottomLeft: Radius.circular(16),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Pengeluaran',
                            style: TextStyle(
                              color:
                                  transactionViewModel.transactionType ==
                                      'expense'
                                  ? const Color(0xFF4CAF50)
                                  : Colors.white,
                              fontWeight:
                                  transactionViewModel.transactionType ==
                                      'expense'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => transactionViewModel.updateType('income'),
                        child: Container(
                          decoration: BoxDecoration(
                            color:
                                transactionViewModel.transactionType == 'income'
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Pemasukan',
                            style: TextStyle(
                              color:
                                  transactionViewModel.transactionType ==
                                      'income'
                                  ? const Color(0xFF4CAF50)
                                  : Colors.white,
                              fontWeight:
                                  transactionViewModel.transactionType ==
                                      'income'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  hintText: 'Rp 0',
                ),
                onChanged: transactionViewModel.updateAmount,
              ),
              const SizedBox(height: 24),
              const Text(
                'Kategori',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children:
                    (transactionViewModel.transactionType == 'expense'
                            ? transactionViewModel.expenseCategories
                            : transactionViewModel.incomeCategories)
                        .map((category) {
                          final selected =
                              transactionViewModel.category == category;
                          return ChoiceChip(
                            label: Text(category),
                            selected: selected,
                            selectedColor: const Color(0xFFE8F5E9),
                            backgroundColor: const Color(0xFFF5F5F5),
                            labelStyle: TextStyle(
                              color: selected
                                  ? const Color(0xFF4CAF50)
                                  : Colors.black,
                            ),
                            onSelected: (_) =>
                                transactionViewModel.selectCategory(category),
                          );
                        })
                        .toList(),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<WalletModel>(
                initialValue: transactionViewModel.selectedWallet,
                items: homeViewModel.wallets.map((wallet) {
                  return DropdownMenuItem(
                    value: wallet,
                    child: Text(wallet.name),
                  );
                }).toList(),
                onChanged: transactionViewModel.selectWallet,
                decoration: const InputDecoration(labelText: 'Dari Dompet'),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: transactionViewModel.selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.light(
                            primary: Color(0xFF4CAF50),
                            onPrimary: Colors.white,
                            onSurface: Colors.black,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null &&
                      picked != transactionViewModel.selectedDate) {
                    transactionViewModel.selectDate(picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        DateFormat(
                          'dd/MM/yyyy',
                        ).format(transactionViewModel.selectedDate),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                ),
                onChanged: transactionViewModel.updateDescription,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: transactionViewModel.isSaving
                    ? null
                    : () async {
                        final success = await transactionViewModel
                            .saveTransaction(userId);
                        if (success && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Transaksi tersimpan.'),
                            ),
                          );
                          transactionViewModel.reset();
                          Navigator.pop(context);
                        }
                      },
                child: transactionViewModel.isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Text(
                        'Simpan Transaksi',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
