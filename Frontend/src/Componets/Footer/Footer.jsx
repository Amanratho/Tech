import React from "react";
import { Link } from "react-router-dom";
import { FaEnvelope, FaPhoneAlt, FaMapMarkerAlt } from "react-icons/fa";
import { useTranslation } from "react-i18next";

const Footer = () => {
  const { t } = useTranslation();

  return (
    <footer className="bg-white text-[var(--text-main)] pt-8 pb-24 md:pb-8 border-t border-[var(--border-color)]">
      <div className="max-w-5xl mx-auto px-6 text-center">
        {/* 1. BRAND NAME */}
        <h2 className="text-xl font-extrabold tracking-wide mb-1">
          Rent<span className="text-[var(--primary)]">Veda</span>
        </h2>
        <p className="text-[var(--text-muted)] text-xs mb-5">
          {t("tagline") || "Smart Digital Diary for Machinery Rental Businesses"}
        </p>

        {/* 2. COMPLIANCE & NAVIGATION LINKS */}
        <div className="flex flex-wrap justify-center gap-x-5 gap-y-2 mb-6 text-xs font-semibold text-[#374151]">
          <Link to="/about" className="hover:text-[var(--primary)] transition-colors">
            About Us
          </Link>
          <Link to="/pricing" className="hover:text-[var(--primary)] transition-colors">
            Pricing (INR)
          </Link>
          <Link to="/contact" className="hover:text-[var(--primary)] transition-colors">
            Contact Us
          </Link>
          <Link to="/privacy-policy" className="hover:text-[var(--primary)] transition-colors">
            Privacy Policy
          </Link>
          <Link to="/terms-and-conditions" className="hover:text-[var(--primary)] transition-colors">
            Terms &amp; Conditions
          </Link>
          <Link to="/refund-policy" className="hover:text-[var(--primary)] transition-colors">
            Refund &amp; Cancellation
          </Link>
        </div>

        {/* 3. CONTACT DETAILS */}
        <div className="flex flex-wrap justify-center gap-3 mb-6">
          <a
            href="mailto:support@rentveda.com"
            className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-[#f9fafb] border border-[var(--border-color)] text-[var(--text-main)] text-xs hover:border-[var(--primary)] transition-all"
          >
            <FaEnvelope className="text-[var(--primary)]" /> support@rentveda.com
          </a>
          <a
            href="tel:+919109124564"
            className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-[#f9fafb] border border-[var(--border-color)] text-[var(--text-main)] text-xs hover:border-[var(--primary)] transition-all"
          >
            <FaPhoneAlt className="text-[var(--primary)]" /> +91 9109124564
          </a>
          <span className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-[#f9fafb] border border-[var(--border-color)] text-[var(--text-muted)] text-xs">
            <FaMapMarkerAlt className="text-[var(--primary)]" /> Madhya Pradesh, India
          </span>
        </div>

        {/* 4. COPYRIGHT & LEGAL ENTITY */}
        <div className="border-t border-[var(--border-color)] pt-5">
          <p className="text-xs text-[var(--text-muted)]">
            &copy; {new Date().getFullYear()} RentVeda (Operated by Aman Rathod). All rights reserved.
          </p>
        </div>
      </div>
    </footer>
  );
};

export default Footer;
