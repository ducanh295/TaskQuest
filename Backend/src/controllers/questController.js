const Quest = require('../models/Quest');
const User = require('../models/User');

const { calculateExpMax, getCharacterStage, getDifficultyStats, calculateHpMax, calculateEnergyMax } = require('../utils/gameLogic');


// lấy đanh sách quest
const getQuests = async (req, res) => {
    try {
        const quests = await Quest.find({ user_id: req.user._id }).sort({ created_at: -1 });
        res.json({
            success: true,
            count: quests.length,
            data: quests
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};


// tạo quest
const createQuest = async (req, res) => {
    try {
        // lấy dữ liệu
        const { name, description, category, difficulty, deadline } = req.body;
        const stats = getDifficultyStats(difficulty);

        if (!stats) {
            return res.status(400).json({
                success: false,
                message: 'Difficulty không hợp lệ!'
            });
        }
        //tạo quest 
        const quest = await Quest.create({
            user_id: req.user._id,
            name,
            description,
            category,
            difficulty,
            deadline,
            ...stats
        });
        res.status(201).json({
            success: true,
            message: `Quest "${name}" [${difficulty}] đã được tạo!`,
            data: quest
        })
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

//edit quest
const updateQuest = async (req, res) => {
    try {
        // req.params.id = lấy :id từ URL (ví dụ: /api/quests/abc123 → id = "abc123")
        const quest = await Quest.findById(req.params.id);
        if (!quest) {
            return res.status(404).json({ success: false, message: 'Không tìm thấy quest!' });
        }
        // Chỉ cho sửa quest đang active (đã complete/failed thì không sửa được)
        if (quest.status !== 'active') {
            return res.status(400).json({ success: false, message: 'Không thể sửa quest đã hoàn thành/thất bại!' });
        }
        // Lấy dữ liệu mới từ body
        const { name, description, category, difficulty, deadline } = req.body;
        // Nếu user đổi difficulty → phải tính lại trọng số
        if (difficulty && difficulty !== quest.difficulty) {
            const newStats = getDifficultyStats(difficulty);
            if (!newStats) {
                return res.status(400).json({ success: false, message: 'Difficulty không hợp lệ!' });
            }
            quest.difficulty = difficulty;
            quest.energy_cost = newStats.energy_cost;
            quest.exp_reward = newStats.exp_reward;
            quest.gold_reward = newStats.gold_reward;
            quest.hp_penalty = newStats.hp_penalty;
        }
        // Cập nhật các trường khác (nếu có gửi lên)
        if (name) quest.name = name;
        if (description !== undefined) quest.description = description;
        if (category) quest.category = category;
        if (deadline) quest.deadline = deadline;
        await quest.save();
        res.json({ success: true, message: '✏️ Quest đã được cập nhật!', data: quest });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
}

//delete quest
const deleteQuest = async (req, res) => {
    try {
        const quest = await Quest.findById(req.params.id);
        if (!quest) {
            return res.status(404).json({
                success: false, message: "Không tìm thấy quest"
            });
        }
        await Quest.findByIdAndDelete(req.params.id);
        res.json({ success: true, message: 'Quest đã bị xoá !' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};


// active quest
const completeQuest = async (req, res) => {
    try {
        //tìm quest và user
        const quest = await Quest.findById(req.params.id);
        if (!quest) {
            return res.status(404).json({ success: false, message: 'Không tìm thấy quest' });
        }
        if (quest.status !== 'active') {
            return res.status(400).json({ success: false, message: 'Quest này không còn active' });
        }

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

        // kiểm tra enegry
        let rewarded = false; //đánh dấu: user có nhận thưởng ko
        if (user.energy >= quest.energy_cost) {
            // nếu còn enegry -> trừ enegry & cộng thưởng
            user.energy -= quest.energy_cost;
            user.exp += quest.exp_reward;
            user.gold += quest.gold_reward;
            rewarded = true;
        }
        // HẾT ENERGY → rewarded vẫn = false, user KHÔNG nhận gì

        //đánh dấu quest hoàn thành 

        quest.status = 'completed';
        quest.completed_at = new Date();
        await quest.save();

        // Kiểm tra level up
        let leveledUp = false;

        if (rewarded) {
            let loopCount = 0;
            while (user.exp >= user.exp_max) {
                if (user.level >= 100) { // Max level
                    user.level = 100;
                    user.exp = user.exp_max - 1;
                    break;
                }
                if (loopCount > 10000) { // Safety loop limit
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
                user.hp_max = calculateHpMax(user.level);
                user.energy_max = calculateEnergyMax(user.level);
                user.hp = user.hp_max;
                user.energy = user.energy_max;
                user.character_stage = getCharacterStage(user.level);
            }
        }

        await user.save();

        res.json({
            success: true,
            rewarded,
            leveledUp,
            message: rewarded ? `Quest hoàn thành +${quest.exp_reward} EXP +${quest.gold_reward} Gold` : 'Quest hoàn thành nhưng ko nhận thưởng (hết Enegry)',
            user: {
                level: user.level,
                exp: user.exp,
                exp_max: user.exp_max,
                hp: user.hp,
                hp_max: user.hp_max,
                energy: user.energy,
                energy_max: user.energy_max,
                gold: user.gold,
                character_stage: user.character_stage
            }
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

module.exports = {
    getQuests,
    createQuest,
    updateQuest,
    deleteQuest,
    completeQuest
};
