import React from 'react';

const RefundPolicy = () => {
  return (
    <div className="min-h-screen bg-[#f9f9f9] pt-20 pb-12 px-4">
      <div className="max-w-3xl mx-auto bg-white rounded-3xl border border-[#e2e2e2] p-6 md:p-8 text-[#1f2937] leading-relaxed shadow-sm">
        <h1 className="text-2xl font-extrabold border-b-2 border-[#f59e0b] pb-3 mb-4 text-[#1a1c1c]">
          Refund &amp; Cancellation Policy for RentVeda
        </h1>
        <p className="text-xs text-[#6b7280] mb-6">
          <strong>Effective Date:</strong> May 21, 2026 &bull; <strong>Legal Entity:</strong> RentVeda (Sole Proprietorship by Aman Rathod)
        </p>

        <h2 className="text-base font-bold mt-5 mb-2 text-[#1a1c1c]">1. Digital SaaS Subscription Services</h2>
        <p className="text-sm text-[#4b5563]">
          RentVeda is a Software-as-a-Service (SaaS) platform for machinery rental tracking, digital billing, and expense management. Payments made on RentVeda are exclusively for SaaS subscription plans (Monthly ₹30, Quarterly ₹85, and Annual ₹300 in INR) to access software features on the RentVeda mobile app and web portal.
        </p>

        <h2 className="text-base font-bold mt-5 mb-2 text-[#1a1c1c]">2. Cancellation Policy</h2>
        <p className="text-sm text-[#4b5563]">
          Since RentVeda operates on prepaid subscription packs without mandatory auto-debit lock-in, users can stop using or choose not to renew their subscription at any time before the next billing period. Cancellation requests for recurring mandates (if enabled) can be made at least 24 hours prior to the renewal date by contacting our support team.
        </p>

        <h2 className="text-base font-bold mt-5 mb-2 text-[#1a1c1c]">3. Refund Eligibility &amp; Timeline</h2>
        <ul className="list-disc pl-5 space-y-2 text-sm text-[#4b5563]">
          <li>
            <strong>Failed / Duplicate Transactions:</strong> If money is debited from your bank account or UPI app due to a technical or network error, or if a duplicate payment occurs, and your subscription is not activated on RentVeda, the full amount will be automatically refunded to your original payment method within <strong>5 to 7 business days</strong>.
          </li>
          <li>
            <strong>Activated Subscriptions:</strong> As RentVeda is a digital software service delivered immediately upon payment confirmation, completed and activated subscription plans are generally non-refundable. However, genuine technical issues may be reviewed on a case-by-case basis within 48 hours of purchase.
          </li>
        </ul>

        <h2 className="text-base font-bold mt-5 mb-2 text-[#1a1c1c]">4. Contact for Payment &amp; Refund Support</h2>
        <p className="text-sm text-[#4b5563]">
          For any payment-related disputes, refund status inquiries, or cancellations, please reach out within 48 hours of the transaction:<br />
          <strong>Business Name:</strong> RentVeda (Aman Rathod)<br />
          <strong>Email:</strong> support@rentveda.com / techdiary562@gmail.com<br />
          <strong>Phone:</strong> +91 9109124564<br />
          <strong>Location:</strong> Madhya Pradesh, India
        </p>
      </div>
    </div>
  );
};

export default RefundPolicy;
