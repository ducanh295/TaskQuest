// === SHOP CONTROLLER — MUA + DÙNG VẬT PHẨM ===
const ShopItem = require('../models/ShopItem');
const Inventory = require('../models/Inventory');
const User = require('../models/User');

// GET /api/shop/items — Danh sách vật phẩm bán
const getShopItems = async (req, res) => {
  try {
    const items = await ShopItem.find();
    res.json({ success: true, data: items });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// POST /api/shop/buy/:itemId — Mua vật phẩm
const buyItem = async (req, res) => {
  try {
    const item = await ShopItem.findById(req.params.itemId);
    if (!item) {
      return res.status(404).json({ success: false, message: 'Item not found!' });
    }

    const user = await User.findById(req.user._id);

    // Kiểm tra đủ gold
    if (user.gold < item.price) {
      return res.status(400).json({
        success: false,
        message: 'Not enough gold!',
        need: item.price,
        have: user.gold
      });
    }

    // Trừ gold
    user.gold -= item.price;
    await user.save();

    // Thêm vào inventory (tìm slot cũ hoặc tạo mới)
    let inventory = await Inventory.findOne({
      user_id: req.user._id,
      item_id: item._id
    });

    if (inventory) {
      inventory.quantity += 1; // đã có → tăng số lượng
      inventory.last_purchased_at = new Date();
      await inventory.save();
    } else {
      inventory = await Inventory.create({ // chưa có → tạo mới
        user_id: req.user._id,
        item_id: item._id,
        item_name: item.name,
        quantity: 1
      });
    }

    res.json({
      success: true,
      message: `Purchased ${item.name_en}!`,
      gold_remaining: user.gold,
      quantity: inventory.quantity
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// POST /api/inventory/use/:itemId — Sử dụng vật phẩm
const useItem = async (req, res) => {
  try {
    // Tìm item trong kho user
    const inventory = await Inventory.findOne({
      user_id: req.user._id,
      item_id: req.params.itemId
    });

    if (!inventory || inventory.quantity <= 0) {
      return res.status(400).json({ success: false, message: 'Item not available!' });
    }

    // Lấy thông tin item gốc (effect_type, effect_value)
    const item = await ShopItem.findById(req.params.itemId);
    const user = await User.findById(req.user._id);

    // Áp dụng hiệu ứng theo loại
    if (item.effect_type === 'hp') {
      // Bình Máu: hồi HP, không vượt hp_max
      user.hp = Math.min(user.hp + item.effect_value, user.hp_max);
    } else if (item.effect_type === 'shield') {
      // Khiên: thêm shield_count
      user.shield_count += item.effect_value;
    }

    inventory.quantity -= 1; // trừ 1 cái
    await inventory.save();
    await user.save();

    res.json({
      success: true,
      message: `Used ${item.name_en}!`,
      effect: { type: item.effect_type, value: item.effect_value },
      user: {
        hp: user.hp,
        hp_max: user.hp_max,
        shield_count: user.shield_count
      },
      quantity_remaining: inventory.quantity
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// GET /api/inventory — Xem kho đồ
const getInventory = async (req, res) => {
  try {
    const items = await Inventory.find({
      user_id: req.user._id,
      quantity: { $gt: 0 } // chỉ lấy item có số lượng > 0
    });
    res.json({ success: true, data: items });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

module.exports = { getShopItems, buyItem, useItem, getInventory };
