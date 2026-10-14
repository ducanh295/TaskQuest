const express = require('express');
const router = express.Router();
const { levelUp, levelDown, addGold, removeGold, addShield, removeShield, triggerCronjob, addExp } = require('../controllers/adminController');

router.post('/level-up', levelUp);
router.post('/level-down', levelDown);
router.post('/add-exp', addExp);
router.post('/add-gold', addGold);
router.post('/remove-gold', removeGold);
router.post('/add-shield', addShield);
router.post('/remove-shield', removeShield);
router.post('/trigger-cronjob', triggerCronjob);

module.exports = router;
