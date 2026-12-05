import React, { useEffect } from "react";
import { BrowserRouter as Router, Routes, Route, useNavigate, useLocation } from "react-router-dom";
import { App as CapApp } from "@capacitor/app";
import Navbar from "./Componets/Navbar/Navbar";
import Home from "./Componets/Home/Home";
import Welcome from "./Componets/Login/Welcome";
import Machinery from "./Componets/Machinery/Machinery";
import PaymentTracking from "./Componets/PaymentTracking/PaymentTracking";
import Profile from "./Componets/UserProfile/Profile";
import StartEntry from "./Componets/StartEntery/StartEntery";
import ScrollTop from "./Componets/ScrollToTop/ScrollTop";
import Contact from "./Componets/Contact/Contact";
import AboutUs from './Componets/About/AboutUs';
import MachineRegistration from "./Componets/MachineRegistration/MachineRegistration";
import UpdateMachinery from "./Componets/Machinery_Update/UpdateMachinery";
import MachineMaintenanceApp from "./Componets/Machine_Mantainanec/MachineMaintan";
import Billing from "./Componets/Feature/Billing";
import Invoice from "./Componets/Invoice/Invoice";
import EditProfile from "./Componets/UserProfile/EditProfile";
import EditMachine from "./Componets/Machinery_Update/EditMachine";
import Feature from "./Componets/Feature/Feature";
import Statement from "./Componets/Statement/Statement";
import Tracker from "./Componets/Tracker/Tracker";
import Calculator from "./Componets/Calculator/Calculator";
import PrivacyPolicy from './Componets/PrivacyPolicy/PrivacyPolicy';
import RefundPolicy from './Componets/RefundPolicy/RefundPolicy';
import TermsAndConditions from './Componets/TermsAndConditions/TermsAndConditions';
import PendingPayments from "./Componets/PendingPayments/PendingPayments";
import EODDashboard from "./Componets/EODDashboard/EODDashboard";
import Pricing from "./Componets/Pricing/Pricing";
import Footer from "./Componets/Footer/Footer";


// ─── AppShell: lives INSIDE Router so it can use useNavigate/useLocation ───
function AppShell() {
  const navigate = useNavigate();
  const location = useLocation();

  // Hardware Back Button Interception (Android)
  useEffect(() => {
    const handler = CapApp.addListener("backButton", () => {
      const isRoot = location.pathname === "/" || location.pathname === "/home";
      if (isRoot) {
        CapApp.exitApp();
      } else {
        navigate(-1);
      }
    });

    return () => {
      handler.then((h) => h.remove());
    };
  }, [location.pathname, navigate]);

  return (
    <>
      <ScrollTop />
      <div className="app">
        <Navbar />
        <Routes>
          <Route path="/" element={<Home />} />
          <Route path="/contact" element={<Contact />} />
          <Route path="/login" element={<Welcome />} />
          <Route path="/about" element={<AboutUs />} />
          <Route path="/insta" element={<AboutUs />} />
          <Route path="/facebook" element={<AboutUs />} />
          <Route path="/github" element={<AboutUs />} />
          <Route path="/linkedin" element={<AboutUs />} />
          <Route path="/profile" element={<Profile />} />
          <Route path="/EditProfile" element={<EditProfile />} />
          <Route path="/bill-history" element={<Billing />} />
          <Route path="/payment-tracking" element={<PaymentTracking />} />
          <Route path="/pending-payments" element={<PendingPayments />} />
          <Route path="/eod-dashboard" element={<EODDashboard />} />
          <Route path="/machinery" element={<Machinery />} />
          <Route path="/start-entry" element={<StartEntry />} />
          <Route path="/feature" element={<Feature />} />
          <Route path="/tracker" element={<Tracker />} />
          <Route path="/invoice" element={<Invoice />} />
          <Route path="/statement" element={<Statement />} />
          <Route path="/add-machinery" element={<MachineRegistration />} />
          <Route path="/machine-maintenance" element={<MachineMaintenanceApp />} />
          <Route path="/machinery-update" element={<UpdateMachinery />} />
          <Route path="/Machinery-Update/edit-machine/:id" element={<EditMachine />} />
          <Route path="/calculator" element={<Calculator />} />
          <Route path="/privacy-policy" element={<PrivacyPolicy />} />
          <Route path="/refund-policy" element={<RefundPolicy />} />
          <Route path="/terms-and-conditions" element={<TermsAndConditions />} />
          <Route path="/pricing" element={<Pricing />} />
        </Routes>
        <Footer />
      </div>
    </>
  );
}

function App() {
  return (
    <Router
      future={{
        v7_startTransition: true, // Enable future flag for v7
      }}
    >
      <AppShell />
    </Router>
  );
}

export default App;
