const Rental = require("../models/RentalModel");
const Maintenance = require("../models/machineMaintenanceModel");

const calculateRentalTotal = (price, quantity, rentType, customTotal, paidAmount, pendingAmount) => {
  if (customTotal != null && !isNaN(Number(customTotal)) && Number(customTotal) > 0) {
    return Math.round(Number(customTotal) * 100) / 100;
  }
  const paid = Number(paidAmount) || 0;
  const pending = Number(pendingAmount) || 0;
  if (paid + pending > 0) {
    return Math.round((paid + pending) * 100) / 100;
  }
  const p = Number(price) || 0;
  const q = Number(quantity) || 0;
  if (rentType && rentType.toString().toLowerCase().includes("hour")) {
    const qtyStr = quantity != null ? quantity.toString().trim() : "0";
    if (qtyStr.includes(".")) {
      const parts = qtyStr.split(".");
      const hours = parseFloat(parts[0]) || 0;
      const minPart = parts[1].padEnd(2, "0").substring(0, 2);
      const mins = parseFloat(minPart) || 0;
      const totalHours = hours + (mins / 60.0);
      return Math.round(p * totalHours * 100) / 100;
    }
  }
  return Math.round(p * q * 100) / 100;
};


exports.addRentalEntry = async (req, res) => {
  try {
    const {
      customerName,
      mobileNumber,
      address,
      operatorName,
      price,
      quantity,
      paidAmount,
      pendingAmount,
      uid,
      machineId,
      rentType,
      jobWork,
      reminderDate,
      reminderStatus,
      customerMobile,
    } = req.body;
    // Validate reminderDate: cannot be more than 1 year ahead
    if (reminderDate) {
      const remDate = new Date(reminderDate);
      const maxAllowedDate = new Date();
      maxAllowedDate.setFullYear(maxAllowedDate.getFullYear() + 1);
      maxAllowedDate.setDate(maxAllowedDate.getDate() + 1); // 1 day grace for timezone diffs
      if (remDate > maxAllowedDate) {
        return res.status(400).json({
          message: "Reminder date cannot be more than 1 year in the future",
        });
      }
    }

    const totalAmount = calculateRentalTotal(
      price,
      quantity,
      rentType,
      req.body.totalAmount,
      paidAmount,
      pendingAmount
    );
    const numPending = Number(pendingAmount) || 0;
    const cleanPending = numPending < 1.0 ? 0 : numPending;
    const cleanPaid = Number(paidAmount) || 0;

    const newRental = new Rental({
      customerName,
      mobileNumber,
      address,
      operatorName,
      price,
      quantity,
      totalAmount,
      paidAmount: cleanPaid,
      pendingAmount: cleanPending,
      uid,
      machineId,
      rentType,
      jobWork,
      reminderDate,
      reminderStatus: cleanPending <= 0 ? "PAID" : (reminderStatus || "PENDING"),
      customerMobile,
    });
    await newRental.save();

    res
      .status(201)
      .json({ message: "Rental entry added successfully", data: newRental });
  } catch (error) {
    res
      .status(500)
      .json({ message: "Error adding rental entry", error: error.message });
  }
};

exports.getAllRentals = async (req, res) => {
  try {
    const { uid } = req.body;

    const rentals = await Rental.find({ uid });
    res.status(200).json(rentals);
  } catch (error) {
    res.status(500).json({ message: "Error fetching rentals", error: error.message });
  }
};

exports.getRentalsByMachineId = async (req, res) => {
  try {
    const { machineId } = req.body;

    const rentals = await Rental.find({ machineId });

    // Always return an array — never 404 for empty results
    res.status(200).json(rentals || []);
  } catch (error) {
    res.status(500).json({ message: "Error fetching rentals", error: error.message });
  }
};

exports.updatePayment = async (req, res) => {
  try {
    const { _id, id, reminderId, paidAmount, pendingAmount } = req.body;
    const targetId = _id || id || reminderId;

    if (!targetId) {
      return res.status(400).json({ message: "Rental ID is required" });
    }

    const numPending = Number(pendingAmount) || 0;
    const cleanPending = numPending < 1.0 ? 0 : numPending;
    const cleanPaid = Number(paidAmount) || 0;

    const updateFields = { paidAmount: cleanPaid, pendingAmount: cleanPending };
    if (cleanPending <= 0) {
      updateFields.reminderStatus = "PAID";
    }

    const updatedRental = await Rental.findByIdAndUpdate(
      targetId,
      updateFields,
      { new: true }
    );

    if (!updatedRental) {
      return res.status(404).json({ message: 'Rental entry not found' });
    }

    return res.status(200).json({ message: 'Payment updated successfully', data: updatedRental });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'Error updating payment', error: error.message });
  }
};

// Edit Rental Entry (Full Update)
exports.editRental = async (req, res) => {
  try {
    const {
      _id,
      customerName,
      mobileNumber,
      address,
      operatorName,
      price,
      quantity,
      paidAmount,
      pendingAmount,
      rentType,
      jobWork,
      reminderDate,
      reminderStatus,
      customerMobile,
    } = req.body;

    if (!_id) {
      return res.status(400).json({ message: "Rental ID is required" });
    }

    // Validate reminderDate: cannot be more than 1 year ahead
    if (reminderDate) {
      const remDate = new Date(reminderDate);
      const maxAllowedDate = new Date();
      maxAllowedDate.setFullYear(maxAllowedDate.getFullYear() + 1);
      maxAllowedDate.setDate(maxAllowedDate.getDate() + 1); // 1 day grace for timezone diffs
      if (remDate > maxAllowedDate) {
        return res.status(400).json({
          message: "Reminder date cannot be more than 1 year in the future",
        });
      }
    }

    const numPending = Number(pendingAmount) || 0;
    const cleanPending = numPending < 1.0 ? 0 : numPending;
    const cleanPaid = Number(paidAmount) || 0;

    const totalAmount = calculateRentalTotal(
      price,
      quantity,
      rentType,
      req.body.totalAmount,
      cleanPaid,
      cleanPending
    );

    const updatedRental = await Rental.findByIdAndUpdate(
      _id,
      {
        customerName,
        mobileNumber,
        address,
        operatorName,
        price,
        quantity,
        totalAmount,
        paidAmount: cleanPaid,
        pendingAmount: cleanPending,
        ...(rentType ? { rentType } : {}),
        jobWork,
        reminderDate,
        reminderStatus: cleanPending <= 0 ? "PAID" : (reminderStatus || "PENDING"),
        customerMobile,
        isEdited: true,
        $inc: { editCount: 1 },
        updatedAt: new Date(),
      },
      { new: true }
    );

    if (!updatedRental) {
      return res.status(404).json({ message: "Rental entry not found" });
    }

    return res.status(200).json({
      message: "Rental updated successfully",
      data: updatedRental,
    });
  } catch (error) {
    console.error("Error editing rental:", error);
    return res.status(500).json({
      message: "Error updating rental",
      error: error.message,
    });
  }
};

// Delete Multiple Rentals (Bills)
exports.deleteMultipleRentals = async (req, res) => {
  try {
    const { ids } = req.body;

    if (!ids || ids.length === 0) {
      return res.status(400).json({ message: "No bills selected for deletion" });
    }

    const result = await Rental.deleteMany({
      _id: { $in: ids }
    });

    return res.status(200).json({
      success: true,
      message: `${result.deletedCount} bills deleted successfully!`,
      deletedCount: result.deletedCount
    });

  } catch (error) {
    console.error("Error deleting multiple rentals:", error);
    return res.status(500).json({
      success: false,
      message: "Error deleting bills",
      error: error.message
    });
  }
};

// Get Customer Details by Mobile Number — strictly scoped to the requesting user
exports.getCustomerByMobile = async (req, res) => {
  try {
    const rawMobile = (req.params.mobileNumber || "").toString().trim();
    // uid must be supplied as a query param: /customer/:mobile?uid=xxx
    const uid = (req.query.uid || "").toString().trim();

    if (!uid) {
      return res.status(400).json({ message: "uid query parameter is required" });
    }

    const digits = rawMobile.replace(/\D/g, "");
    const last10 = digits.length >= 10 ? digits.slice(-10) : digits;
    const mobileCandidates = Array.from(
      new Set([
        rawMobile,
        digits,
        last10,
        last10 ? `91${last10}` : "",
        last10 ? `+91${last10}` : "",
      ].filter(Boolean))
    );

    // Scope the lookup strictly to THIS user only — prevents cross-user data leaks
    const entries = await Rental.find({
      uid,
      mobileNumber: { $in: mobileCandidates },
    })
      .sort({ createdAt: -1 })
      .limit(10)
      .select("customerName address createdAt")
      .lean();

    if (!entries || entries.length === 0) {
      return res.status(404).json({ message: "Customer not found" });
    }

    const customerName =
      entries.map((e) => (e.customerName || "").trim()).find(Boolean) || "";
    const address =
      entries.map((e) => (e.address || "").trim()).find(Boolean) || "";

    res.status(200).json({
      customerName,
      address,
    });
  } catch (error) {
    res.status(500).json({ message: "Error fetching customer details", error: error.message });
  }
};

// Fetch active pending reminders (status is 'PENDING' and pendingAmount > 0)
exports.getPendingReminders = async (req, res) => {
  try {
    const uid = req.body.uid || req.query.uid;
    if (!uid) {
      return res.status(400).json({ message: "User ID (uid) is required" });
    }

    const reminders = await Rental.find({
      uid,
      reminderStatus: "PENDING",
      pendingAmount: { $gte: 1 },
      reminderDate: { $ne: null }
    }).sort({ reminderDate: 1 });

    res.status(200).json(reminders);
  } catch (error) {
    console.error("Error fetching reminders:", error);
    res.status(500).json({ message: "Error fetching active reminders", error: error.message });
  }
};

// Update just reminderDate or pendingAmount
exports.updateReminderDetails = async (req, res) => {
  try {
    const { _id, reminderDate, pendingAmount } = req.body;
    if (!_id) {
      return res.status(400).json({ message: "Rental ID is required" });
    }

    const updateFields = {};
    if (reminderDate !== undefined) {
      if (reminderDate) {
        const remDate = new Date(reminderDate);
        const maxAllowedDate = new Date();
        maxAllowedDate.setFullYear(maxAllowedDate.getFullYear() + 1);
        maxAllowedDate.setDate(maxAllowedDate.getDate() + 1);
        if (remDate > maxAllowedDate) {
          return res.status(400).json({
            message: "Reminder date cannot be more than 1 year in the future",
          });
        }
      }
      updateFields.reminderDate = reminderDate;
    }
    if (pendingAmount !== undefined) updateFields.pendingAmount = pendingAmount;

    const updatedRental = await Rental.findByIdAndUpdate(
      _id,
      updateFields,
      { new: true }
    );

    if (!updatedRental) {
      return res.status(404).json({ message: "Rental entry not found" });
    }

    res.status(200).json({ message: "Reminder updated successfully", data: updatedRental });
  } catch (error) {
    console.error("Error updating reminder details:", error);
    res.status(500).json({ message: "Error updating reminder details", error: error.message });
  }
};

// Delete a reminder (CANCEL) or mark it as PAID
exports.deleteOrCompleteReminder = async (req, res) => {
  try {
    const { _id, id, action } = req.body;
    const targetId = _id || id;
    if (!targetId) {
      return res.status(400).json({ message: "Rental ID is required" });
    }

    let updatedRental;
    if (action === "PAID" || action === "COMPLETE") {
      const rental = await Rental.findById(targetId);
      if (!rental) {
        return res.status(404).json({ message: "Rental entry not found" });
      }

      const paidAmt = Number(rental.paidAmount) + Number(rental.pendingAmount);
      updatedRental = await Rental.findByIdAndUpdate(
        targetId,
        {
          reminderStatus: "PAID",
          paidAmount: paidAmt,
          pendingAmount: 0
        },
        { new: true }
      );
    } else if (action === "DELETE" || action === "CANCEL") {
      updatedRental = await Rental.findByIdAndUpdate(
        targetId,
        {
          reminderStatus: "CANCELLED",
          reminderDate: null
        },
        { new: true }
      );
    } else {
      return res.status(400).json({ message: "Invalid action. Supported actions are 'PAID', 'DELETE', and 'CANCEL'" });
    }

    res.status(200).json({ message: `Reminder updated successfully`, data: updatedRental });
  } catch (error) {
    console.error("Error performing reminder action:", error);
    res.status(500).json({ message: "Error processing reminder action", error: error.message });
  }
};

// ─── EOD / Business Summary ────────────────────────────────────────────────────
// GET /api/rentals/eod-summary?uid=...&startDate=...&endDate=...
exports.getEODSummary = async (req, res) => {
  try {
    const { uid, startDate, endDate } = req.query;

    if (!uid) {
      return res.status(400).json({ message: "uid is required" });
    }

    // Build a robust UTC date range — always cover the full end-day
    const start = startDate ? new Date(startDate) : new Date();
    start.setUTCHours(0, 0, 0, 0);

    const end = endDate ? new Date(endDate) : new Date(startDate || new Date());
    end.setUTCHours(23, 59, 59, 999);

    // Run both aggregations in parallel for performance
    const [rentalResult, maintenanceResult] = await Promise.all([
      // 1. Sum paidAmount (income) and pendingAmount from Rental collection
      Rental.aggregate([
        {
          $match: {
            uid,
            createdAt: { $gte: start, $lte: end },
          },
        },
        {
          $group: {
            _id: null,
            totalIncome: { $sum: "$paidAmount" },
            totalPending: { $sum: "$pendingAmount" },
            totalBilled: { $sum: "$totalAmount" },
            count: { $sum: 1 },
          },
        },
      ]),

      // 2. Sum expenses from Maintenance collection (type = "expense")
      Maintenance.aggregate([
        {
          $match: {
            uid,
            type: "expense",
            date: { $gte: start, $lte: end },
          },
        },
        {
          $group: {
            _id: null,
            totalExpenses: { $sum: "$amount" },
          },
        },
      ]),
    ]);

    const income = rentalResult[0]?.totalIncome || 0;
    const pending = rentalResult[0]?.totalPending || 0;
    const billed = rentalResult[0]?.totalBilled || 0;
    const count = rentalResult[0]?.count || 0;
    const expenses = maintenanceResult[0]?.totalExpenses || 0;
    const netProfit = income - expenses;

    res.status(200).json({
      totalIncome: income,
      totalPending: pending,
      totalBilled: billed,
      totalExpenses: expenses,
      netProfit,
      entryCount: count,
      dateRange: {
        from: start.toISOString(),
        to: end.toISOString(),
      },
    });
  } catch (error) {
    console.error("Error fetching EOD summary:", error);
    res.status(500).json({ message: "Failed to fetch EOD summary", error: error.message });
  }
};