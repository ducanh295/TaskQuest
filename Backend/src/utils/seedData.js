// === SEED DATA — TẠO SẴN VẬT PHẨM SHOP KHI SERVER KHỞI ĐỘNG ===
const ShopItem = require('../models/ShopItem');

const seedShopItems = async () => {
  const count = await ShopItem.countDocuments(); // đếm số item hiện có
  if (count > 0) return; // đã có rồi → bỏ qua, không tạo trùng

  await ShopItem.create([
    {
      name: 'Bình Máu',
      name_en: 'Health Potion',
      description: 'Restore 20 HP. For those who want redemption.',
      price: 50,
      effect_type: 'hp',
      effect_value: 20,
      icon: 'healing'
    },
    {
      name: 'Khiên Bảo Hộ',
      name_en: 'Shield Protection',
      description: 'Freeze punishment. Use 1 Shield instead of losing Level when HP=0.',
      price: 150,
      effect_type: 'shield',
      effect_value: 1,
      icon: 'shield'
    }
  ]);
  console.log('🛒 Shop items đã được tạo sẵn!');
};

module.exports = seedShopItems;
