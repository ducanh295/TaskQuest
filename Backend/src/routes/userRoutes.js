const express = require('express');
const router = express.Router();
const { getMe, changePassword, updateMe } = require('../controllers/userController');

router.get('/me', getMe); // GET /api/users/me
router.put('/me', updateMe); // PUT /api/users/me
router.put('/change-password', changePassword); // PUT /api/users/change-password

module.exports = router;
