const nodemailer = require('nodemailer');

function getTransporter() {
  const user = (process.env.SMTP_USER || '').trim();
  const pass = (process.env.SMTP_PASS || '').replace(/\s+/g, '').trim();

  if (user && pass) {
    const host = (process.env.SMTP_HOST || 'smtp.gmail.com').trim();
    const isGmail = host.includes('gmail');

    if (isGmail) {
      return nodemailer.createTransport({
        service: 'gmail',
        auth: { user, pass }
      });
    }

    const port = Number(process.env.SMTP_PORT) || 587;
    const secure = process.env.SMTP_SECURE !== undefined ? process.env.SMTP_SECURE === 'true' : (port === 465);

    return nodemailer.createTransport({
      host,
      port,
      secure,
      auth: { user, pass },
      tls: { rejectUnauthorized: false }
    });
  }

  // Console logging transport for local dev & testing
  return {
    sendMail: async (options) => {
      console.log('\n==================================================');
      console.log('📧 [EMAIL SENT SIMULATION]');
      console.log(`TO: ${options.to}`);
      console.log(`SUBJECT: ${options.subject}`);
      console.log('BODY:');
      console.log(options.text || options.html);
      console.log('==================================================\n');
      return { messageId: 'simulated_' + Date.now() };
    }
  };
}

async function sendResetPasswordEmail(toEmail, otpCode) {
  const transporter = getTransporter();
  const senderEmail = (process.env.SMTP_USER || '').trim() || 'support@paanparlour.com';

  const mailOptions = {
    from: `"Paan Parlour Support" <${senderEmail}>`,
    to: toEmail,
    subject: 'Paan Parlour - Password Reset Verification Code',
    text: `Your Paan Parlour password reset OTP is: ${otpCode}. It is valid for 15 minutes.`,
    html: `
      <div style="font-family: Arial, sans-serif; max-width: 500px; margin: 0 auto; padding: 20px; border: 1px solid #e0e0e0; border-radius: 12px; background-color: #fafafa;">
        <h2 style="color: #064e3b; text-align: center; margin-bottom: 20px;">Paan Parlour</h2>
        <h3 style="color: #333;">Password Reset Request</h3>
        <p style="color: #555; font-size: 15px;">We received a request to reset your password. Use the 6-digit OTP verification code below:</p>
        <div style="text-align: center; margin: 30px 0;">
          <span style="font-size: 32px; font-weight: bold; letter-spacing: 6px; color: #059669; background: #e6f4ea; padding: 12px 24px; border-radius: 8px; display: inline-block;">${otpCode}</span>
        </div>
        <p style="color: #777; font-size: 13px;">This code is valid for 15 minutes. If you did not request a password reset, please ignore this email.</p>
        <hr style="border: none; border-top: 1px solid #e0e0e0; margin-top: 25px;">
        <p style="color: #aaa; font-size: 12px; text-align: center;">&copy; ${new Date().getFullYear()} Paan Parlour Home Delivery. All rights reserved.</p>
      </div>
    `
  };

  try {
    const info = await transporter.sendMail(mailOptions);
    console.log(`\x1b[32m%s\x1b[0m`, `📧 [EMAIL SUCCESS] Reset OTP (${otpCode}) successfully delivered to inbox: ${toEmail}`);
    return info;
  } catch (smtpErr) {
    console.warn('\x1b[33m%s\x1b[0m', `[EMAIL WARNING] SMTP delivery failed (${smtpErr.message}). Falling back to Console OTP Output.`);
    console.log('\n==================================================');
    console.log('📧 [EMAIL OTP CODE]');
    console.log(`TO: ${toEmail}`);
    console.log(`VERIFICATION OTP: ${otpCode}`);
    console.log('==================================================\n');
    return { messageId: 'fallback_' + Date.now() };
  }
}

async function sendVerificationOtpEmail(toEmail, otpCode, name = '') {
  const transporter = getTransporter();
  const senderEmail = (process.env.SMTP_USER || '').trim() || 'support@paanparlour.com';
  const greetingName = name ? ` ${name}` : '';

  const mailOptions = {
    from: `"Paan Parlour Support" <${senderEmail}>`,
    to: toEmail,
    subject: 'Paan Parlour - Registration Email Verification Code',
    text: `Hello${greetingName}, your Paan Parlour registration verification OTP code is: ${otpCode}. It is valid for 15 minutes.`,
    html: `
      <div style="font-family: Arial, sans-serif; max-width: 500px; margin: 0 auto; padding: 20px; border: 1px solid #e0e0e0; border-radius: 12px; background-color: #fafafa;">
        <h2 style="color: #064e3b; text-align: center; margin-bottom: 20px;">Paan Parlour</h2>
        <h3 style="color: #333;">Verify Your Email Address</h3>
        <p style="color: #555; font-size: 15px;">Hello${greetingName}, welcome to Paan Parlour! Use the 6-digit OTP verification code below to complete your registration:</p>
        <div style="text-align: center; margin: 30px 0;">
          <span style="font-size: 32px; font-weight: bold; letter-spacing: 6px; color: #059669; background: #e6f4ea; padding: 12px 24px; border-radius: 8px; display: inline-block;">${otpCode}</span>
        </div>
        <p style="color: #777; font-size: 13px;">This code is valid for 15 minutes. If you did not attempt to register on Paan Parlour, please ignore this email.</p>
        <hr style="border: none; border-top: 1px solid #e0e0e0; margin-top: 25px;">
        <p style="color: #aaa; font-size: 12px; text-align: center;">&copy; ${new Date().getFullYear()} Paan Parlour Home Delivery. All rights reserved.</p>
      </div>
    `
  };

  try {
    const info = await transporter.sendMail(mailOptions);
    console.log(`\x1b[32m%s\x1b[0m`, `📧 [EMAIL SUCCESS] Registration OTP (${otpCode}) successfully delivered to inbox: ${toEmail}`);
    return info;
  } catch (smtpErr) {
    console.warn('\x1b[33m%s\x1b[0m', `[EMAIL WARNING] SMTP delivery failed (${smtpErr.message}). Falling back to Console OTP Output.`);
    console.log('\n==================================================');
    console.log('📧 [REGISTRATION VERIFICATION OTP CODE]');
    console.log(`TO: ${toEmail}`);
    console.log(`VERIFICATION OTP: ${otpCode}`);
    console.log('==================================================\n');
    return { messageId: 'fallback_' + Date.now() };
  }
}

module.exports = { sendResetPasswordEmail, sendVerificationOtpEmail };

