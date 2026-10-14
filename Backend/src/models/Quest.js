const mongoose = require('mongoose');

const questSchema = new mongoose.Schema({
    user_id: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },

    name: { type: String, required: true },
    description: { type: String, default: '' },
    category: { type: String, default: 'Other' },

    difficulty: { type: String, enum: ['E', 'S', 'C'], required: true },
    energy_cost: { type: Number, required: true },
    exp_reward: { type: Number, required: true },
    gold_reward: { type: Number, required: true },
    hp_penalty: { type: Number, required: true },

    deadline: { type: Date, required: true },
    status: { type: String, enum: ['active', 'completed', 'failed'], default: 'active' },
    completed_at: { type: Date, default: null },
    created_at: { type: Date, default: Date.now },
});

const Quest = mongoose.model('Quest', questSchema);
module.exports = Quest;