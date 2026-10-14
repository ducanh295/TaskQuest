// === CRONJOB — SỰ KIỆN NỬA ĐÊM (00:00 mỗi ngày) ===
const cron = require('node-cron');
const Quest = require('../models/Quest');
const User = require('../models/User');
const { calculateExpMax, getCharacterStage, calculateHpMax, calculateEnergyMax } = require('./gameLogic');

const runMidnightLogic = async () => {
  console.log('🌙 Chạy logic Midnight Cronjob...');
  try {
    const now = new Date();
    const overdueQuests = await Quest.find({ deadline: { $lt: now }, status: 'active' });
    const questIds = overdueQuests.map(q => q._id);
    if (questIds.length > 0) {
      await Quest.updateMany({ _id: { $in: questIds } }, { status: 'failed' });
    }

    const userPenalties = {};
    overdueQuests.forEach(quest => {
      const uid = quest.user_id.toString();
      if (!userPenalties[uid]) userPenalties[uid] = 0;
      userPenalties[uid] += quest.hp_penalty;
    });

    for (const [userId, totalPenalty] of Object.entries(userPenalties)) {
      const user = await User.findById(userId);
      if (!user) continue;
      user.hp -= totalPenalty;

      if (user.hp <= 0) {
        if (user.shield_count > 0) {
          user.shield_count -= 1;
          user.hp = user.hp_max;
          console.log(`🛡️ ${user.username} dùng Khiên (còn ${user.shield_count})`);
        } else if (user.level > 1) {
          user.level -= 1;
          user.gold = Math.floor(user.gold * 0.5);
          user.exp = 0;
          user.exp_max = calculateExpMax(user.level);
          user.character_stage = getCharacterStage(user.level);
          user.hp_max = calculateHpMax(user.level);
          user.energy_max = calculateEnergyMax(user.level);
          user.hp = user.hp_max;
          user.energy = user.energy_max;
          console.log(`⬇️ ${user.username} GIÁNG CẤP xuống Lv.${user.level}`);
        } else {
          user.hp = 1;
        }
      }
      await user.save();
    }

    const allUsers = await User.find({});
    for (const u of allUsers) {
      if (u.energy !== u.energy_max) {
        u.energy = u.energy_max;
        await u.save();
      }
    }
    console.log(`🌙 Logic Midnight xong: ${overdueQuests.length} quest failed.`);
  } catch (error) {
    console.error('❌ Lỗi logic Midnight:', error.message);
  }
};

const startCronJobs = () => {
  cron.schedule('0 0 * * *', runMidnightLogic);
  console.log('⏰ Cronjob đã đặt lịch: 00:00 mỗi ngày');
};

module.exports = { startCronJobs, runMidnightLogic };
