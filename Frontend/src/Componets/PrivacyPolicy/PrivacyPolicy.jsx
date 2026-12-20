import React from 'react';

const PrivacyPolicy = () => {
  return (
    <div className="min-h-screen bg-[#f9f9f9] pt-20 pb-12 px-4">
      <div className="max-w-3xl mx-auto bg-white rounded-3xl border border-[#e2e2e2] p-6 md:p-8 text-[#1f2937] leading-relaxed shadow-sm">
        <h1 className="text-2xl font-extrabold border-b-2 border-[#f59e0b] pb-3 mb-4 text-[#1a1c1c]">
          Privacy Policy for RentVeda
        </h1>
        <p className="text-xs text-[#6b7280] mb-6">
          <strong>Effective Date:</strong> May 21, 2026 &bull; <strong>Operated By:</strong> Aman Rathod (Sole Proprietorship)
        </p>

        <h2 className="text-base font-bold mt-5 mb-2 text-[#1a1c1c]">1. Introduction</h2>
        <p className="text-sm text-[#4b5563]">
          Welcome to RentVeda. RentVeda (operated as a Sole Proprietorship by Aman Rathod) provides a digital SaaS platform for agricultural and heavy machinery owners to track daily rental operations, generate bills/statements, and manage expenses. We value your privacy and are committed to protecting your personal data.
        </p>

        <h2 className="text-base font-bold mt-5 mb-2 text-[#1a1c1c]">2. Information We Collect</h2>
        <ul className="list-disc pl-5 space-y-2 text-sm text-[#4b5563]">
          <li><strong>Account Information:</strong> Your name, mobile number (for OTP authentication), and optional company name/email.</li>
          <li><strong>Business &amp; Operational Data:</strong> Machinery details, work logs (time, GPS area, distance), rental bills, and expense records that you enter into the app.</li>
          <li><strong>Payment Information:</strong> For subscription payments (e.g., ₹30/month, ₹85/3 months, ₹300/year), we use secure RBI-compliant payment gateways such as PhonePe Payment Gateway. We do <strong>not</strong> collect or store your UPI PIN, CVV, card numbers, or netbanking passwords on our servers.</li>
        </ul>

        <h2 className="text-base font-bold mt-5 mb-2 text-[#1a1c1c]">3. How We Use Your Information</h2>
        <ul className="list-disc pl-5 space-y-2 text-sm text-[#4b5563]">
          <li>To provide, maintain, and sync your RentVeda machinery and billing diary across devices.</li>
          <li>To verify and activate your SaaS subscription plans and maintain transaction receipts.</li>
          <li>To send OTPs, payment confirmations, and pending payment reminder notifications.</li>
        </ul>

        <h2 className="text-base font-bold mt-5 mb-2 text-[#1a1c1c]">4. Data Sharing &amp; Security</h2>
        <p className="text-sm text-[#4b5563]">
          We do not sell or rent your personal or business data to third parties. Data is shared strictly with authorized infrastructure and payment gateway partners (such as PhonePe) solely to process your subscription transactions and deliver core app services.
        </p>

        <h2 className="text-base font-bold mt-5 mb-2 text-[#1a1c1c]">5. Contact Us</h2>
        <p className="text-sm text-[#4b5563]">
          If you have any questions about this Privacy Policy or wish to request data deletion, please contact us:<br />
          <strong>Email:</strong> support@rentveda.com / techdiary562@gmail.com<br />
          <strong>Phone:</strong> +91 9109124564<br />
          <strong>Location:</strong> Madhya Pradesh, India
        </p>
      </div>
    </div>
  );
};

export default PrivacyPolicy;
