const User = require('../models/User');
const Quest = require('../models/Quest');
const { runMidnightLogic } = require('../utils/cronjobs');
const { calculateExpMax, getCharacterStage, calculateHpMax, calculateEnergyMax } = require('../utils/gameLogic');

const levelUp = async (req, res) => {
  try {
    const user = await User.findById(req.user._id);
    user.level += 1;
    user.exp = 0;
    user.exp_max = calculateExpMax(user.level);
    user.character_stage = getCharacterStage(user.level);
    user.hp_max = calculateHpMax(user.level);
    user.energy_max = calculateEnergyMax(user.level);
    user.hp = user.hp_max;
    user.energy = user.energy_max;
    await user.save();
    res.json({ success: true, message: 'Leveled up!', level: user.level });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

const levelDown = async (req, res) => {
  try {
    const user = await User.findById(req.user._id);
    if (user.level > 1) {
      user.level -= 1;
      user.exp = 0;
      user.exp_max = calculateExpMax(user.level);
      user.character_stage = getCharacterStage(user.level);
      user.hp_max = calculateHpMax(user.level);
      user.energy_max = calculateEnergyMax(user.level);
      user.gold = Math.floor(user.gold * 0.5);
      user.hp = user.hp_max;
      user.energy = user.energy_max;
      await user.save();
    }
    res.json({ success: true, message: 'Leveled down!', level: user.level });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

const addExp = async (req, res) => {
  try {
    const { amount } = req.body;
    if (!amount || amount <= 0) return res.status(400).json({ success: false, message: 'Invalid EXP amount' });

    const user = await User.findById(req.user._id);

    // Tự động sửa lỗi nếu acc bị lố cấp do bug cũ
    if (user.level > 100) {
      user.level = 100;
      user.exp = 0;
      user.exp_max = calculateExpMax(100);
      user.hp_max = calculateHpMax(100);
      user.energy_max = calculateEnergyMax(100);
      user.hp = user.hp_max;
      user.energy = user.energy_max;
      user.character_stage = getCharacterStage(100);
    }

    user.exp += amount;

    // Handle level up if needed
    let leveledUp = false;
    let loopCount = 0;
    while (user.exp >= user.exp_max) {
      if (user.level >= 100) { // Max level cap
        user.level = 100;
        user.exp = user.exp_max - 1;
        break;
      }
      if (loopCount > 10000) { // Safety break
        user.exp = user.exp_max - 1;
        break;
      }
      user.exp -= user.exp_max;
      user.level += 1;
      user.exp_max = calculateExpMax(user.level);
      leveledUp = true;
      loopCount++;
    }

    if (leveledUp) {
      user.character_stage = getCharacterStage(user.level);
      user.hp_max = calculateHpMax(user.level);
      user.energy_max = calculateEnergyMax(user.level);
      user.hp = user.hp_max;
      user.energy = user.energy_max;
    }

    await user.save();
    res.json({ success: true, message: `Added ${amount} EXP!`, exp: user.exp, level: user.level });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

const addGold = async (req, res) => {
  try {
    const user = await User.findById(req.user._id);
    user.gold += 500;
    await user.save();
    res.json({ success: true, message: 'Added 500 Gold!', gold: user.gold });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

const removeGold = async (req, res) => {
  try {
    const user = await User.findById(req.user._id);
    user.gold = Math.max(0, user.gold - 500);
    await user.save();
    res.json({ success: true, message: 'Removed 500 Gold!', gold: user.gold });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

const addShield = async (req, res) => {
  try {
    const user = await User.findById(req.user._id);
    user.shield_count += 1;
    await user.save();
    res.json({ success: true, message: 'Added 1 Shield!', shield: user.shield_count });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

const removeShield = async (req, res) => {
  try {
    const user = await User.findById(req.user._id);
    user.shield_count = Math.max(0, user.shield_count - 1);
    await user.save();
    res.json({ success: true, message: 'Removed 1 Shield!', shield: user.shield_count });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

const triggerCronjob = async (req, res) => {
  try {
    // Ép deadline của tất cả quest đang active của user về hôm qua
    const yesterday = new Date();
    yesterday.setDate(yesterday.getDate() - 1);
    await Quest.updateMany(
      { user_id: req.user._id, status: 'active' },
      { $set: { deadline: yesterday } }
    );
    
    // Chạy logic nửa đêm để trượt quest
    await runMidnightLogic();
    
    res.json({ success: true, message: 'Midnight logic triggered!' });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

module.exports = { levelUp, levelDown, addGold, removeGold, addShield, removeShield, triggerCronjob, addExp };
