import 'package:flutter/material.dart';

enum MethodType { ewallet, bank }

/// Satu metode transfer (e-wallet atau bank).
class TransferMethod {
  final String id;
  final String name;

  /// Tulisan di dalam kotak logo (belum logo asli, sama seperti desain Figma).
  final String label;
  final double labelSize; // ukuran huruf untuk logo 40 dp
  final Color color;
  final Color labelColor;
  final MethodType type;

  const TransferMethod({
    required this.id,
    required this.name,
    required this.label,
    required this.color,
    required this.type,
    this.labelSize = 11,
    this.labelColor = Colors.white,
  });

  bool get isBank => type == MethodType.bank;
  String get typeLabel => isBank ? 'Bank' : 'E-Wallet';
  String get numberLabel => isBank ? 'Nomor Rekening' : 'Nomor $name';
}

/// Akun yang sudah dihubungkan ke satu metode.
class ConnectedAccount {
  final String number;
  final String ownerName;

  /// Teks tampilan khusus (opsional). Kalau kosong, nomor disamarkan otomatis.
  final String? display;

  const ConnectedAccount({
    required this.number,
    required this.ownerName,
    this.display,
  });

  /// Contoh: 0812 •••• 6789 (e-wallet) / BCA •••• 7890 (bank).
  String masked(TransferMethod m) {
    final d = display;
    if (d != null) return d;
    final n = number;
    final tail = n.length <= 4 ? n : n.substring(n.length - 4);
    if (m.isBank) return '${m.name} •••• $tail';
    final head = n.length <= 4 ? n : n.substring(0, 4);
    return '$head •••• $tail';
  }
}

/// Daftar semua metode + status terhubung + metode yang sedang dipilih.
/// Satu sumber data untuk halaman Tarik Dana dan Metode Transfer.
class TransferMethodStore extends ChangeNotifier {
  static final TransferMethodStore instance = TransferMethodStore._();

  TransferMethodStore._() {
    // Sesuai desain Figma: DANA sudah terhubung dan terpilih.
    // Mau mencoba sheet "Hubungkan DANA"? Hapus 3 baris di bawah ini.
    _accounts['dana'] = const ConnectedAccount(
      number: '0123456789',
      ownerName: '',
      display: '0123456789',
    );
    _selectedId = 'dana';
  }

  static const List<TransferMethod> ewallets = [
    TransferMethod(
        id: 'dana',
        name: 'Dana',
        label: 'DANA',
        color: Color(0xFF118EEA),
        type: MethodType.ewallet,
        labelSize: 11),
    TransferMethod(
        id: 'ovo',
        name: 'OVO',
        label: 'OVO',
        color: Color(0xFF4C2A86),
        type: MethodType.ewallet,
        labelSize: 12),
    TransferMethod(
        id: 'gopay',
        name: 'GoPay',
        label: 'GoPay',
        color: Color(0xFF00AED6),
        type: MethodType.ewallet,
        labelSize: 10),
    TransferMethod(
        id: 'shopeepay',
        name: 'ShopeePay',
        label: 'SPay',
        color: Color(0xFFEE4D2D),
        type: MethodType.ewallet,
        labelSize: 10),
    TransferMethod(
        id: 'linkaja',
        name: 'LinkAja',
        label: 'Link',
        color: Color(0xFFE82529),
        type: MethodType.ewallet,
        labelSize: 11),
  ];

  static const List<TransferMethod> banks = [
    TransferMethod(
        id: 'bca',
        name: 'BCA',
        label: 'BCA',
        color: Color(0xFF0B5FAE),
        type: MethodType.bank,
        labelSize: 12),
    TransferMethod(
        id: 'bri',
        name: 'BRI',
        label: 'BRI',
        color: Color(0xFF00529C),
        type: MethodType.bank,
        labelSize: 12),
    TransferMethod(
        id: 'mandiri',
        name: 'Mandiri',
        label: 'Mandiri',
        color: Color(0xFF003D79),
        type: MethodType.bank,
        labelSize: 9),
    TransferMethod(
        id: 'bni',
        name: 'BNI',
        label: 'BNI',
        color: Color(0xFFF26B1D),
        type: MethodType.bank,
        labelSize: 12),
    TransferMethod(
        id: 'bsi',
        name: 'BSI',
        label: 'BSI',
        color: Color(0xFF00A39D),
        type: MethodType.bank,
        labelSize: 12),
    TransferMethod(
        id: 'cimb',
        name: 'CIMB Niaga',
        label: 'CIMB',
        color: Color(0xFFC8102E),
        type: MethodType.bank,
        labelSize: 10),
    TransferMethod(
        id: 'permata',
        name: 'Permata',
        label: 'Permata',
        color: Color(0xFF5FA320),
        type: MethodType.bank,
        labelSize: 8.5),
    TransferMethod(
        id: 'jago',
        name: 'Bank Jago',
        label: 'Jago',
        color: Color(0xFFFFB800),
        type: MethodType.bank,
        labelSize: 11,
        labelColor: Color(0xFF1A1A1A)),
  ];

  static List<TransferMethod> get all => [...ewallets, ...banks];

  final Map<String, ConnectedAccount> _accounts = {};
  late String _selectedId;

  bool isConnected(String id) => _accounts.containsKey(id);
  ConnectedAccount? accountOf(String id) => _accounts[id];

  TransferMethod get selected =>
      all.firstWhere((m) => m.id == _selectedId, orElse: () => ewallets.first);

  ConnectedAccount? get selectedAccount => _accounts[_selectedId];

  void connect(TransferMethod m, String number, String ownerName) {
    _accounts[m.id] = ConnectedAccount(number: number, ownerName: ownerName);
    notifyListeners();
  }

  /// Hanya metode yang sudah terhubung yang bisa dipilih.
  void select(String id) {
    if (!isConnected(id) || _selectedId == id) return;
    _selectedId = id;
    notifyListeners();
  }
}