import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
import axios from "axios";
import { toast } from "../../utils/toastService";
import { useTranslation } from "react-i18next";
import { API_BASE_URL } from "../../config";
import {
  FaUser,
  FaEnvelope,
  FaCommentDots,
  FaPaperPlane,
  FaChevronLeft,
  FaPhoneAlt,
  FaMapMarkerAlt,
  FaBuilding,
  FaClock,
} from "react-icons/fa";

const Contact = () => {
  const { t } = useTranslation();
  const navigate = useNavigate();
  const [formData, setFormData] = useState({
    name: "",
    email: "",
    message: "",
  });

  const [loading, setLoading] = useState(false);

  const handleChange = (e) => {
    setFormData({ ...formData, [e.target.name]: e.target.value });
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!formData.name.trim() || !formData.email.trim() || !formData.message.trim()) {
      toast.error("Please fill all fields.");
      return;
    }
    setLoading(true);
    try {
      if (API_BASE_URL) {
        await axios.post(`${API_BASE_URL}/api/otp/contact`, formData);
      }
      toast.success("Message Sent! Our support team will contact you soon.");
      setFormData({ name: "", email: "", message: "" });
    } catch (err) {
      toast.error(err.response?.data?.error || "Failed to send message. Please email us directly.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex flex-col pt-16 pb-12" style={{ backgroundColor: "var(--bg-main)" }}>
      {/* Top Header */}
      <div className="max-w-3xl w-full mx-auto px-4 pt-4">
        <div className="flex items-center mb-4">
          <button
            type="button"
            onClick={() => navigate(-1)}
            className="p-2 rounded-full mr-3 bg-white border border-[var(--border-color)] active:scale-95"
            aria-label="Back"
          >
            <FaChevronLeft className="text-[var(--text-main)] text-sm" />
          </button>
          <h1 className="text-xl font-extrabold tracking-wide text-[var(--text-main)]">
            {t("contactUs") || "Contact Us"}
          </h1>
        </div>

        {/* Official Business & Support Contact Details */}
        <div className="bg-white border border-[var(--border-color)] rounded-3xl p-5 mb-6 shadow-sm">
          <h2 className="text-sm font-extrabold text-[var(--text-main)] mb-3 uppercase tracking-wider">
            Customer Support &amp; Business Information
          </h2>
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 text-xs text-[#4b5563]">
            <div className="flex items-start gap-2.5">
              <FaBuilding className="text-[#795900] mt-0.5 flex-shrink-0" />
              <div>
                <p className="font-bold text-[#1a1c1c]">Trade / Legal Entity</p>
                <p>RentVeda (Sole Proprietorship — Aman Rathod)</p>
              </div>
            </div>
            <div className="flex items-start gap-2.5">
              <FaPhoneAlt className="text-[#795900] mt-0.5 flex-shrink-0" />
              <div>
                <p className="font-bold text-[#1a1c1c]">Support Phone / WhatsApp</p>
                <a href="tel:+919109124564" className="text-[#795900] font-semibold hover:underline">
                  +91 9109124564
                </a>
              </div>
            </div>
            <div className="flex items-start gap-2.5">
              <FaEnvelope className="text-[#795900] mt-0.5 flex-shrink-0" />
              <div>
                <p className="font-bold text-[#1a1c1c]">Official Email</p>
                <p>support@rentveda.com / techdiary562@gmail.com</p>
              </div>
            </div>
            <div className="flex items-start gap-2.5">
              <FaMapMarkerAlt className="text-[#795900] mt-0.5 flex-shrink-0" />
              <div>
                <p className="font-bold text-[#1a1c1c]">Operating Address</p>
                <p>Madhya Pradesh, India</p>
              </div>
            </div>
            <div className="flex items-start gap-2.5 sm:col-span-2">
              <FaClock className="text-[#795900] mt-0.5 flex-shrink-0" />
              <div>
                <p className="font-bold text-[#1a1c1c]">Support Hours</p>
                <p>Monday to Saturday, 9:00 AM – 7:00 PM IST</p>
              </div>
            </div>
          </div>
        </div>

        {/* Contact Form Card */}
        <div className="bg-white border border-[var(--border-color)] rounded-3xl p-5 shadow-sm">
          <p className="text-sm mb-5 leading-relaxed" style={{ color: "var(--text-muted)" }}>
            Have a question about RentVeda plans, machinery tracking, or billing? Send us a message below.
          </p>

          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="relative group">
              <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                <FaUser className="text-[var(--text-muted)] text-sm group-focus-within:text-[var(--primary)] transition-colors" />
              </div>
              <input
                type="text"
                name="name"
                value={formData.name}
                onChange={handleChange}
                required
                placeholder={t("fullNamePlaceholder") || "Your Full Name"}
                className="block w-full pl-12 pr-4 py-3 rounded-full text-sm outline-none border border-[var(--border-color)] focus:border-[var(--primary)] transition-all"
                style={{
                  backgroundColor: "var(--bg-input)",
                  color: "var(--text-main)",
                }}
              />
            </div>

            <div className="relative group">
              <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                <FaEnvelope className="text-[var(--text-muted)] text-sm group-focus-within:text-[var(--primary)] transition-colors" />
              </div>
              <input
                type="email"
                name="email"
                value={formData.email}
                onChange={handleChange}
                required
                placeholder={t("emailPlaceholder") || "Your Email Address"}
                className="block w-full pl-12 pr-4 py-3 rounded-full text-sm outline-none border border-[var(--border-color)] focus:border-[var(--primary)] transition-all"
                style={{
                  backgroundColor: "var(--bg-input)",
                  color: "var(--text-main)",
                }}
              />
            </div>

            <div className="relative group">
              <div className="absolute top-4 left-4 pointer-events-none">
                <FaCommentDots className="text-[var(--text-muted)] text-sm group-focus-within:text-[var(--primary)] transition-colors" />
              </div>
              <textarea
                name="message"
                value={formData.message}
                onChange={handleChange}
                required
                rows="4"
                placeholder={t("messagePlaceholder") || "Write your message..."}
                className="block w-full pl-12 pr-4 py-3 rounded-3xl text-sm outline-none border border-[var(--border-color)] focus:border-[var(--primary)] transition-all resize-none"
                style={{
                  backgroundColor: "var(--bg-input)",
                  color: "var(--text-main)",
                }}
              />
            </div>

            <motion.button
              type="submit"
              whileTap={{ scale: 0.97 }}
              disabled={loading}
              className="w-full py-3 rounded-full font-bold text-sm shadow-md flex items-center justify-center gap-2"
              style={{
                backgroundColor: "var(--primary)",
                color: "#000000",
              }}
            >
              {loading ? (
                <span className="animate-spin h-5 w-5 border-2 border-black border-t-transparent rounded-full"></span>
              ) : (
                <>
                  {t("sendMessage") || "Send Message"} <FaPaperPlane className="text-xs" />
                </>
              )}
            </motion.button>
          </form>
        </div>
      </div>
    </div>
  );
};

export default Contact;
