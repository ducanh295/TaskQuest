const express = require('express');
const router = express.Router();

const {
    getQuests,
    createQuest,
    updateQuest,
    deleteQuest,
    completeQuest
} = require('../controllers/questController');
// Gắn route → controller
router.get('/', getQuests);             // GET    /api/quests
router.post('/', createQuest);          // POST   /api/quests
router.put('/:id', updateQuest);        // PUT    /api/quests/:id
router.delete('/:id', deleteQuest);     // DELETE /api/quests/:id
router.post('/:id/complete', completeQuest); // POST /api/quests/:id/complete
module.exports = router;