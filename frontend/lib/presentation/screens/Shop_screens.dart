import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/theme/system_colors.dart';
import '../../data/api_service.dart';

class ShopContent extends StatefulWidget {
  const ShopContent({super.key});

  @override
  State<ShopContent> createState() => _ShopContentState();
}

class _ShopContentState extends State<ShopContent> {
  List<dynamic> _shopItems = [];
  List<dynamic> _inventory = [];
  Map<String, dynamic>? _user;
  bool _isLoading = true;
  int _tabIndex = 0; // 0=Shop, 1=Inventory

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final shopRes = await ApiService.getShopItems();
      final invRes = await ApiService.getInventory();
      final profileRes = await ApiService.getProfile();
      if (mounted) {
        setState(() {
          _shopItems = shopRes.data['data'] ?? [];
          _inventory = invRes.data['data'] ?? [];
          _user = profileRes.data['data'];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _buyItem(String itemId) async {
    try {
      final res = await ApiService.buyItem(itemId);
      _showSnack('✅ ${res.data['message']}');
      _loadData();
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> _useItem(String itemId) async {
    try {
      final res = await ApiService.useItem(itemId);
      _showSnack('✅ ${res.data['message']}');
      _loadData();
    } catch (e) {
      _handleError(e);
    }
  }

  void _handleError(dynamic e) {
    String msg = 'Error!';
    if (e is DioException && e.response != null) msg = e.response?.data['message'] ?? 'Failed!';
    _showSnack(msg);
  }

  void _showSnack(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: const AssetImage('assets/Design/Dashboard_bg.png'),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(SystemColors.black.withValues(alpha: 0.5), BlendMode.darken),
            ),
          ),
        ),
        SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: SystemColors.neonCyan))
              : Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text('[ SHOP ]',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: SystemColors.neonCyan, fontSize: 28,
                                fontFamily: 'SVN-Agency', fontWeight: FontWeight.bold,
                                letterSpacing: 4,
                                shadows: [Shadow(color: SystemColors.neonCyan, blurRadius: 12)])),
                          ),
                          Row(
                            children: [
                              Text('${_user?['gold'] ?? 0}',
                                style: const TextStyle(color: SystemColors.goldYellow, fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 4),
                              const Icon(Icons.monetization_on, color: SystemColors.goldYellow, size: 20),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),
                    // Tab bar
                    Row(children: [_buildTab('SHOP', 0), _buildTab('INVENTORY', 1)]),

                    // Content
                    Expanded(child: _tabIndex == 0 ? _buildShopList() : _buildInventoryList()),
                    const SizedBox(height: 60), // space cho navbar
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildTab(String label, int index) {
    final isActive = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(
              color: isActive ? SystemColors.neonCyan : Colors.transparent, width: 2)),
          ),
          child: Text(label, textAlign: TextAlign.center,
            style: TextStyle(color: isActive ? SystemColors.neonCyan : SystemColors.textSecondary,
              fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
        ),
      ),
    );
  }

  Widget _buildShopList() {
    if (_shopItems.isEmpty) {
      return const Center(child: Text('Shop is empty', style: TextStyle(color: SystemColors.textSecondary)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _shopItems.length,
      itemBuilder: (context, index) {
        final item = _shopItems[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SystemColors.panelBg,
            border: Border.all(color: SystemColors.neonCyan, width: 2),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [BoxShadow(color: SystemColors.neonCyan.withValues(alpha: 0.2), blurRadius: 8)],
          ),
          child: Row(
            children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  color: SystemColors.black, borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: SystemColors.neonCyan.withValues(alpha: 0.5)),
                ),
                child: Icon(
                  item['effect_type'] == 'hp' ? Icons.favorite : Icons.shield,
                  color: item['effect_type'] == 'hp' ? SystemColors.hpRed : SystemColors.neonCyan, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['name_en'] ?? item['name'],
                      style: const TextStyle(color: SystemColors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(item['description'] ?? '',
                      style: const TextStyle(color: SystemColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                children: [
                  Row(children: [
                    Text('${item['price']}', style: const TextStyle(color: SystemColors.goldYellow, fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 2),
                    const Icon(Icons.monetization_on, color: SystemColors.goldYellow, size: 16),
                  ]),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _buyItem(item['_id']),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [SystemColors.neonCyan, SystemColors.action]),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('BUY', style: TextStyle(color: SystemColors.black, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInventoryList() {
    if (_inventory.isEmpty) {
      return const Center(child: Text('Inventory is empty\nBuy items from Shop!',
        textAlign: TextAlign.center,
        style: TextStyle(color: SystemColors.textSecondary, fontSize: 14)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _inventory.length,
      itemBuilder: (context, index) {
        final inv = _inventory[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SystemColors.panelBg,
            border: Border.all(color: SystemColors.goldYellow.withValues(alpha: 0.5), width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(color: SystemColors.black, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.inventory_2, color: SystemColors.goldYellow, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(inv['item_name'] ?? 'Item',
                      style: const TextStyle(color: SystemColors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    Text('Quantity: ${inv['quantity']}',
                      style: const TextStyle(color: SystemColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _useItem(inv['item_id']),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: SystemColors.neonCyan),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('USE', style: TextStyle(color: SystemColors.neonCyan, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
