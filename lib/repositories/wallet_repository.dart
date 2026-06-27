import 'dart:async';
import '../helpers/database_helper.dart';
import '../models/wallet_model.dart';

class WalletRepository {
  static final WalletRepository instance = WalletRepository._internal();
  factory WalletRepository() => instance;
  WalletRepository._internal();

  final DatabaseHelper _db = DatabaseHelper.instance;
  final StreamController<List<WalletModel>> _walletController =
      StreamController<List<WalletModel>>.broadcast();

  Stream<List<WalletModel>> walletsStream(String userId) {
    _emitWallets(userId);
    return _walletController.stream;
  }

  Future<void> _emitWallets(String userId) async {
    final rows = await _db.query(
      'wallets',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt ASC',
    );
    final wallets = rows.map((row) => WalletModel.fromMap(row)).toList();
    _walletController.add(wallets);
  }

  Future<void> createWallet(String userId, WalletModel wallet) async {
    final id = wallet.id.isEmpty
        ? DateTime.now().millisecondsSinceEpoch.toString()
        : wallet.id;
    await _db.insert('wallets', {
      'id': id,
      'userId': userId,
      'name': wallet.name,
      'type': wallet.type,
      'balance': wallet.balance,
      'createdAt': wallet.createdAt.millisecondsSinceEpoch,
    });
    await _emitWallets(userId);
  }

  Future<void> updateWallet(String userId, WalletModel wallet) async {
    await _db.update(
      'wallets',
      {
        'name': wallet.name,
        'type': wallet.type,
        'balance': wallet.balance,
      },
      where: 'id = ? AND userId = ?',
      whereArgs: [wallet.id, userId],
    );
    await _emitWallets(userId);
  }

  Future<void> deleteWallet(String userId, String walletId) async {
    await _db.delete(
      'wallets',
      where: 'id = ? AND userId = ?',
      whereArgs: [walletId, userId],
    );
    await _emitWallets(userId);
  }

  Future<void> updateWalletBalance(
    String userId,
    String walletId,
    double balance,
  ) async {
    await _db.update(
      'wallets',
      {'balance': balance},
      where: 'id = ? AND userId = ?',
      whereArgs: [walletId, userId],
    );
    await _emitWallets(userId);
  }

  Future<void> createDefaultWallets(String userId) async {
    final defaultWallets = [
      WalletModel(
        id: '',
        name: 'BCA',
        type: 'bank',
        balance: 1500000,
        createdAt: DateTime.now(),
      ),
      WalletModel(
        id: '',
        name: 'Gopay',
        type: 'ewallet',
        balance: 450000,
        createdAt: DateTime.now(),
      ),
      WalletModel(
        id: '',
        name: 'Uang Tunai',
        type: 'cash',
        balance: 250000,
        createdAt: DateTime.now(),
      ),
    ];
    for (var wallet in defaultWallets) {
      await createWallet(userId, wallet);
    }
  }
}