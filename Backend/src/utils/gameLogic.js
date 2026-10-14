// hàm tính công thức để lên lv
function calculateExpMax(level) {
    if (level <= 30) {
        // Giai đoạn 1 (Lv 1 - 30): Lên cấp nhanh
        return 100 + (level - 1) * 30; // Lv 30 cần 970 EXP
    } else if (level <= 70) {
        // Giai đoạn 2 (Lv 31 - 70): Tăng chậm lại
        return 970 + (level - 30) * 15; // Lv 70 cần 1570 EXP
    } else {
        // Giai đoạn 3 (Lv 71 - 100): Trượt dài (Soft Cap)
        return 1600; // Mãi mãi cần 1600 EXP
    }
}

// hàm tính stage nhân vật
function getCharacterStage(level) {
    if (level < 10) return 1; // 1-9: Phase 1
    if (level < 30) return 2; // 10-29: Phase 2
    if (level < 50) return 3; // 30-49: Phase 3
    if (level < 80) return 4; // 50-79: Phase 4
    return 5;                 // 80-100: Phase 5 (Bí ẩn)
}


// Bảng trọng số theo độ khó
function getDifficultyStats(difficulty) {
    const table = {
        'E': { energy_cost: 10, exp_reward: 10, gold_reward: 5, hp_penalty: 10 },
        'C': { energy_cost: 20, exp_reward: 25, gold_reward: 12, hp_penalty: 20 },
        'S': { energy_cost: 30, exp_reward: 45, gold_reward: 25, hp_penalty: 30 },
    };
    return table[difficulty];
}

// Tính HP Max theo Level
function calculateHpMax(level) {
    return 100 + (level - 1) * 20; // Tăng 20 HP mỗi cấp
}

// Tính Energy Max theo Level
function calculateEnergyMax(level) {
    return 100 + (level - 1) * 10; // Tăng 10 Năng lượng mỗi cấp
}

// export các hàm trên
module.exports = {
    calculateExpMax,
    getCharacterStage,
    getDifficultyStats,
    calculateHpMax,
    calculateEnergyMax
}