const router = require('express').Router();
const { auth, requireRole } = require('../middleware/auth');
const {
  register,
  sendRegisterOtp,
  login,
  me,
  listUsers,
  createStaffUser,
  updateUserRole,
  googleAuth,
  removeBuyers,
  forgotPassword,
  resetPassword
} = require('../controllers/authController');

router.post('/send-register-otp', sendRegisterOtp);
router.post('/register', register);
router.post('/login', login);
router.get('/me', auth, me);
router.post('/google', googleAuth);
router.post('/forgot-password', forgotPassword);
router.post('/reset-password', resetPassword);

// Admin-only user & staff management
router.get('/users', auth, requireRole('admin'), listUsers);
router.post('/staff', auth, requireRole('admin'), createStaffUser);
router.patch('/users/:id/role', auth, requireRole('admin'), updateUserRole);
router.delete('/buyers', auth, requireRole('admin'), removeBuyers);
router.post('/remove-buyers', auth, requireRole('admin'), removeBuyers);

module.exports = router;
