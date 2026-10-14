const mongoose = require('mongoose');
const shopSchema = new mongoose.Schema({
    name: { type: String, required: true },
    name_en: { type: String, required: true },
    description: { type: String, default: '' },
    price: { type: Number, required: true },
    effect_type: { type: String, required: true },
    effect_value: { type: Number, required: true },
    icon: { type: String, default: 'default' },
});

const ShopItem = mongoose.model('ShopItem', shopSchema);
module.exports = ShopItem;