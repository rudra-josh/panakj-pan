const router = require('express').Router();
const { register, sendRegisterOtp, login, googleAuth, removeBuyers, forgotPassword, resetPassword } = require('../controllers/authController');

router.post('/send-register-otp', sendRegisterOtp);
router.post('/register', register);
router.post('/login', login);
router.post('/google', googleAuth);
router.post('/forgot-password', forgotPassword);
router.post('/reset-password', resetPassword);
router.delete('/buyers', removeBuyers);
router.post('/remove-buyers', removeBuyers);

module.exports = router;




