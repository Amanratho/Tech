import React from "react";
import { Link } from "react-router-dom";
import { FaCheckCircle, FaShieldAlt, FaTractor } from "react-icons/fa";

const plans = [
  {
    name: "Monthly Plan",
    price: "₹30",
    duration: "1 Month",
    badge: "Starter",
    highlight: false,
    features: [
      "Unlimited Machinery & Tractor Tracking",
      "Hour, Acre, Trip & Distance Work Logs",
      "Instant Digital Bills & PDF Invoices",
      "Pending Payment & WhatsApp Reminders",
      "9 Regional Indian Languages",
    ],
  },
  {
    name: "Quarterly Plan",
    price: "₹85",
    duration: "3 Months",
    badge: "Popular",
    highlight: true,
    features: [
      "All Monthly Plan Features Included",
      "Monthly Statement & Profit Reports",
      "Customer Khata & Payment History",
      "Machine Maintenance & Expense Tracking",
      "Priority WhatsApp Support",
    ],
  },
  {
    name: "Annual Plan",
    price: "₹300",
    duration: "12 Months",
    badge: "Best Value (2 Months Free)",
    highlight: false,
    features: [
      "All Premium SaaS Features for 1 Full Year",
      "Cloud Backup & Multi-Device Sync",
      "Complete EOD & Profit Analytics",
      "Custom Business QR & Branded Bills",
      "Dedicated Phone & Email Support",
    ],
  },
];

const Pricing = () => {
  return (
    <div className="min-h-screen bg-[#f9f9f9] text-[#1a1c1c] pt-20 pb-16 px-4">
      <div className="max-w-5xl mx-auto">
        {/* Header */}
        <div className="text-center mb-10">
          <div className="inline-flex items-center gap-2 bg-[#fffdf0] border border-[#fbc02d]/50 text-[#795900] px-4 py-1.5 rounded-full text-xs font-bold mb-4">
            <FaTractor />
            <span>RentVeda SaaS Subscription Plans</span>
          </div>
          <h1 className="text-2xl md:text-3xl font-extrabold text-[#1a1c1c] mb-3">
            Simple &amp; Transparent Pricing (INR)
          </h1>
          <p className="text-sm text-[#4f4633] max-w-2xl mx-auto leading-relaxed">
            Built for agricultural machinery owners, tractor operators, and JCB/harvester businesses.
            Every new account includes a <strong>30-day welcome trial</strong>. All prices below are in Indian Rupees (INR).
          </p>
        </div>

        {/* Plans Grid */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-10">
          {plans.map((plan) => (
            <div
              key={plan.name}
              className={`bg-white rounded-3xl p-6 flex flex-col justify-between transition-all ${
                plan.highlight
                  ? "border-2 border-[#f59e0b] shadow-lg"
                  : "border border-[#e2e2e2] shadow-sm"
              }`}
            >
              <div>
                <div className="flex items-center justify-between mb-3">
                  <span className="text-xs font-bold uppercase tracking-wider text-[#795900]">
                    {plan.duration}
                  </span>
                  <span
                    className={`text-[10px] font-bold px-2.5 py-1 rounded-full ${
                      plan.highlight
                        ? "bg-[#f59e0b] text-black"
                        : "bg-[#f3f4f6] text-[#4b5563]"
                    }`}
                  >
                    {plan.badge}
                  </span>
                </div>

                <h2 className="text-xl font-extrabold text-[#1a1c1c] mb-1">
                  {plan.name}
                </h2>
                <div className="flex items-baseline gap-1.5 mb-5">
                  <span className="text-3xl font-black text-[#1a1c1c]">
                    {plan.price}
                  </span>
                  <span className="text-xs font-semibold text-[#6b7280]">
                    / {plan.duration} (inclusive of all software features)
                  </span>
                </div>

                <ul className="space-y-2.5 mb-6">
                  {plan.features.map((feat) => (
                    <li key={feat} className="flex items-start gap-2.5 text-xs text-[#374151]">
                      <FaCheckCircle className="text-[#16a34a] mt-0.5 flex-shrink-0" size={14} />
                      <span>{feat}</span>
                    </li>
                  ))}
                </ul>
              </div>

              <Link
                to="/login"
                className={`w-full py-3 rounded-xl text-center text-sm font-bold no-underline hover:no-underline transition-colors ${
                  plan.highlight
                    ? "bg-[#f59e0b] hover:bg-[#d97706] text-black"
                    : "bg-[#1f2937] hover:bg-[#111827] text-white"
                }`}
              >
                Get Started
              </Link>
            </div>
          ))}
        </div>

        {/* Compliance & Payment Note */}
        <div className="bg-white border border-[#e2e2e2] rounded-2xl p-5 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
          <div className="flex items-start gap-3">
            <FaShieldAlt className="text-[#16a34a] mt-1 flex-shrink-0" size={20} />
            <div>
              <h3 className="text-sm font-bold text-[#1a1c1c]">
                Secure Online Payments &amp; Digital Activation
              </h3>
              <p className="text-xs text-[#6b7280] mt-0.5">
                Payments are processed securely in INR via UPI, Cards, and Netbanking. Subscription validity activates immediately upon successful payment.
              </p>
            </div>
          </div>
          <div className="flex gap-3 text-xs font-semibold flex-shrink-0">
            <Link to="/refund-policy" className="text-[#795900] hover:underline">
              Refund Policy
            </Link>
            <span className="text-[#d1d5db]">|</span>
            <Link to="/terms-and-conditions" className="text-[#795900] hover:underline">
              Terms
            </Link>
          </div>
        </div>
      </div>
    </div>
  );
};

export default Pricing;
