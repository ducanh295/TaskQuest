const express = require('express');
const router = express.Router();
const { getShopItems, buyItem, useItem, getInventory } = require('../controllers/shopController');

router.get('/items', getShopItems);          // GET    /api/shop/items
router.post('/buy/:itemId', buyItem);        // POST   /api/shop/buy/:itemId
router.post('/use/:itemId', useItem);        // POST   /api/shop/use/:itemId
router.get('/inventory', getInventory);      // GET    /api/shop/inventory

module.exports = router;
