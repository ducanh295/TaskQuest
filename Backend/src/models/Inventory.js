const mongoose = require('mongoose');
const inventorySchema = new mongoose.Schema({
    user_id: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    item_id: { type: mongoose.Schema.Types.ObjectId, ref: 'ShopItem', required: true },
    item_name: { type: String, required: true },
    quantity: { type: Number, default: 0 },
    last_purchased_at: { type: Date, default: Date.now },
});

const Inventory = mongoose.model('Inventory', inventorySchema);
module.exports = Inventory;