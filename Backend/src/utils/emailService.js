// === EMAIL SERVICE — GỬI EMAIL XÁC THỰC + RESET MẬT KHẨU ===
const nodemailer = require('nodemailer');

// Tạo transporter (kênh gửi mail) dùng Gmail + App Password
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: process.env.EMAIL_USER,  // Gmail sếp
    pass: process.env.EMAIL_PASS,  // App Password (16 ký tự)
  },
});

// Tạo mã OTP 6 chữ số ngẫu nhiên
const generateOTP = () => {
  return Math.floor(100000 + Math.random() * 900000).toString();
};

// Gửi email xác thực tài khoản
const sendVerificationEmail = async (toEmail, code) => {
  const mailOptions = {
    from: `"TaskQuest System" <${process.env.EMAIL_USER}>`,
    to: toEmail,
    subject: '⚔️ TaskQuest — Verify Your Account',
    html: `
      <div style="background:#0A0A14;padding:40px;font-family:monospace;color:#fff;text-align:center;">
        <h1 style="color:#00E5FF;letter-spacing:5px;">TASKQUEST</h1>
        <p style="color:#666680;">SYSTEM VERIFICATION CODE</p>
        <div style="background:#000;border:2px solid #00E5FF;padding:20px;margin:20px auto;max-width:200px;border-radius:4px;">
          <h2 style="color:#00E5FF;letter-spacing:8px;margin:0;font-size:32px;">${code}</h2>
        </div>
        <p style="color:#666680;font-size:12px;">Code expires in 10 minutes.</p>
        <p style="color:#333340;font-size:10px;">If you did not request this, ignore this email.</p>
      </div>
    `,
  };

  await transporter.sendMail(mailOptions);
};

// Gửi email reset mật khẩu
const sendResetPasswordEmail = async (toEmail, code) => {
  const mailOptions = {
    from: `"TaskQuest System" <${process.env.EMAIL_USER}>`,
    to: toEmail,
    subject: '🔑 TaskQuest — Reset Password',
    html: `
      <div style="background:#0A0A14;padding:40px;font-family:monospace;color:#fff;text-align:center;">
        <h1 style="color:#00E5FF;letter-spacing:5px;">TASKQUEST</h1>
        <p style="color:#666680;">PASSWORD RESET CODE</p>
        <div style="background:#000;border:2px solid #FF1744;padding:20px;margin:20px auto;max-width:200px;border-radius:4px;">
          <h2 style="color:#FF1744;letter-spacing:8px;margin:0;font-size:32px;">${code}</h2>
        </div>
        <p style="color:#666680;font-size:12px;">Code expires in 10 minutes.</p>
        <p style="color:#333340;font-size:10px;">If you did not request this, ignore this email.</p>
      </div>
    `,
  };

  await transporter.sendMail(mailOptions);
};

module.exports = { generateOTP, sendVerificationEmail, sendResetPasswordEmail };
