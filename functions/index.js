
const { initializeApp } = require("firebase-admin/app");
const {
  getFirestore,
  Timestamp,
  FieldValue,
} = require("firebase-admin/firestore");
const {
  onCall,
  HttpsError,
} = require("firebase-functions/v2/https");

initializeApp();

const db = getFirestore();

const REGION = "us-central1";
const TIME_ZONE = "Asia/Manila";
const SLOT_CAPACITY = 5;

const ALLOWED_TIMES = [
  "08:00 AM",
  "10:00 AM",
  "12:00 PM",
  "02:00 PM",
  "04:00 PM",
];

const VALID_STATUSES = [
  "pending",
  "confirmed",
  "completed",
  "cancelled",
];

// Allowed appointment status transitions.
const ALLOWED_TRANSITIONS = {
  pending: ["confirmed", "cancelled"],
  confirmed: ["completed", "cancelled"],
  completed: [],
  cancelled: [],
};

// Get the current date and time in Philippine time.
function getClinicDateTime() {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: TIME_ZONE,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    hourCycle: "h23",
  }).formatToParts(new Date());

  const values = {};

  for (const part of parts) {
    if (part.type !== "literal") {
      values[part.type] = part.value;
    }
  }

  return {
    dateKey: `${values.year}-${values.month}-${values.day}`,
    hour: Number(values.hour),
    minute: Number(values.minute),
  };
}

// Convert an appointment time into minutes after midnight.
function getTimeInMinutes(time) {
  const [timePart, period] = time.split(" ");
  let [hours, minutes] = timePart.split(":").map(Number);

  if (period === "PM" && hours !== 12) {
    hours += 12;
  }

  if (period === "AM" && hours === 12) {
    hours = 0;
  }

  return hours * 60 + minutes;
}

// Validate appointment date.
function validateDateKey(dateKey) {
  if (
    typeof dateKey !== "string" ||
    !/^\d{4}-\d{2}-\d{2}$/.test(dateKey)
  ) {
    throw new HttpsError(
      "invalid-argument",
      "A valid appointment date is required."
    );
  }

  const [year, month, day] = dateKey.split("-").map(Number);
  const date = new Date(Date.UTC(year, month - 1, day));

  if (
    date.getUTCFullYear() !== year ||
    date.getUTCMonth() !== month - 1 ||
    date.getUTCDate() !== day
  ) {
    throw new HttpsError(
      "invalid-argument",
      "The appointment date is invalid."
    );
  }

  // Sunday is closed.
  if (date.getUTCDay() === 0) {
    throw new HttpsError(
      "failed-precondition",
      "The clinic is closed on Sundays."
    );
  }

  const clinicNow = getClinicDateTime();

  if (dateKey < clinicNow.dateKey) {
    throw new HttpsError(
      "failed-precondition",
      "Appointments cannot be booked for past dates."
    );
  }

  return date;
}

// Validate appointment time and prevent booking past slots today.
function validateAppointmentTime(time, dateKey) {
  if (!ALLOWED_TIMES.includes(time)) {
    throw new HttpsError(
      "invalid-argument",
      "Please select a valid appointment time."
    );
  }

  const clinicNow = getClinicDateTime();

  if (dateKey === clinicNow.dateKey) {
    const selectedMinutes = getTimeInMinutes(time);
    const currentMinutes =
      clinicNow.hour * 60 + clinicNow.minute;

    if (selectedMinutes <= currentMinutes) {
      throw new HttpsError(
        "failed-precondition",
        "This appointment time has already passed. Please choose a later time."
      );
    }
  }
}

// Generate a unique slot document ID.
function getSlotId(dateKey, appointmentTime) {
  const datePart = dateKey.replace(/-/g, "");

  const timePart = appointmentTime
    .replace(/[^a-zA-Z0-9]/g, "")
    .toUpperCase();

  return `${datePart}_${timePart}`;
}

// Validate an existing slot count.
function getValidBookedCount(slotData) {
  const bookedCount = slotData.bookedCount;

  if (
    !Number.isInteger(bookedCount) ||
    bookedCount < 0 ||
    bookedCount > SLOT_CAPACITY
  ) {
    throw new HttpsError(
      "failed-precondition",
      "The appointment slot has invalid booking information. Please contact the clinic."
    );
  }

  return bookedCount;
}

// Retrieve a user's Firestore profile.
async function getUserProfile(uid) {
  const userSnapshot = await db
    .collection("users")
    .doc(uid)
    .get();

  if (!userSnapshot.exists) {
    throw new HttpsError(
      "not-found",
      "Your user profile could not be found."
    );
  }

  return userSnapshot.data();
}

// PATIENT: Book an appointment.
exports.bookAppointment = onCall(
  { region: REGION },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "Please sign in before booking."
      );
    }

    const uid = request.auth.uid;
    const profile = await getUserProfile(uid);

    if (profile.role !== "patient") {
      throw new HttpsError(
        "permission-denied",
        "Only patients can book appointments."
      );
    }

    const {
      dateKey,
      appointmentTime,
      serviceIds,
    } = request.data || {};

    const appointmentDate = validateDateKey(dateKey);

    validateAppointmentTime(appointmentTime, dateKey);

    // Validate selected services.
    if (
      !Array.isArray(serviceIds) ||
      serviceIds.length === 0 ||
      serviceIds.length > 10 ||
      serviceIds.some(
        (id) => typeof id !== "string" || !id.trim()
      ) ||
      new Set(serviceIds).size !== serviceIds.length
    ) {
      throw new HttpsError(
        "invalid-argument",
        "Please select valid dental services."
      );
    }

    // Retrieve service information from Firestore.
    const serviceRefs = serviceIds.map((id) =>
      db.collection("dental_services").doc(id)
    );

    const serviceSnapshots = await db.getAll(...serviceRefs);

    const selectedServices = serviceSnapshots.map((snapshot) => {
      if (
        !snapshot.exists ||
        snapshot.data().isActive !== true
      ) {
        throw new HttpsError(
          "failed-precondition",
          "One or more selected services are unavailable."
        );
      }

      const service = snapshot.data();

      return {
        id: snapshot.id,
        name: service.name || "",
        duration: service.duration || "",
      };
    });

    // Retrieve patient information from their profile.
    const patientName =
      `${profile.firstName || ""} ${profile.lastName || ""}`.trim() ||
      profile.fullName ||
      "";

    const patientEmail = profile.email || "";
    const patientMobileNumber = profile.mobileNumber || "";

    if (!patientName || !patientEmail) {
      throw new HttpsError(
        "failed-precondition",
        "Your patient profile is incomplete."
      );
    }

    const appointmentRef = db
      .collection("appointments")
      .doc();

    const slotId = getSlotId(dateKey, appointmentTime);

    const slotRef = db
      .collection("appointment_slots")
      .doc(slotId);

    try {
      await db.runTransaction(async (transaction) => {
        const slotSnapshot = await transaction.get(slotRef);

        let bookedCount = 0;

        if (slotSnapshot.exists) {
          bookedCount = getValidBookedCount(
            slotSnapshot.data()
          );
        }

        if (bookedCount >= SLOT_CAPACITY) {
          throw new HttpsError(
            "resource-exhausted",
            "This appointment time is fully booked. Please choose another time."
          );
        }

        const now = FieldValue.serverTimestamp();

        // Update slot capacity.
        transaction.set(
          slotRef,
          {
            dateKey,
            appointmentTime,
            bookedCount: bookedCount + 1,
            capacity: SLOT_CAPACITY,
            updatedAt: now,
            createdAt: slotSnapshot.exists
              ? slotSnapshot.data().createdAt || now
              : now,
          },
          { merge: true }
        );

        // Create appointment record.
        transaction.set(appointmentRef, {
          patientId: uid,
          patientName,
          patientEmail,
          patientMobileNumber,

          serviceIds: selectedServices.map(
            (service) => service.id
          ),

          serviceNames: selectedServices.map(
            (service) => service.name
          ),

          serviceDurations: selectedServices.map(
            (service) => service.duration
          ),

          appointmentDate: Timestamp.fromDate(appointmentDate),
          dateKey,
          appointmentTime,

          status: "pending",
          staffNote: "",

          createdAt: now,
          updatedAt: now,
        });
      });

      return {
        success: true,
        appointmentId: appointmentRef.id,
        message: "Your appointment has been submitted successfully.",
      };
    } catch (error) {
      if (error instanceof HttpsError) {
        throw error;
      }

      console.error("Booking error:", error);

      throw new HttpsError(
        "internal",
        "Unable to complete your booking. Please try again."
      );
    }
  }
);

// RECEPTION STAFF: Update appointment status.
exports.updateAppointmentStatus = onCall(
  { region: REGION },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "Please sign in first."
      );
    }

    const profile = await getUserProfile(request.auth.uid);

    if (profile.role !== "reception_staff") {
      throw new HttpsError(
        "permission-denied",
        "Only Reception Staff can update appointment statuses."
      );
    }

    const {
      appointmentId,
      status,
      staffNote,
    } = request.data || {};

    if (
      typeof appointmentId !== "string" ||
      !appointmentId.trim() ||
      !VALID_STATUSES.includes(status)
    ) {
      throw new HttpsError(
        "invalid-argument",
        "Invalid appointment update details."
      );
    }

    if (
      staffNote !== undefined &&
      typeof staffNote !== "string"
    ) {
      throw new HttpsError(
        "invalid-argument",
        "The staff note must be text."
      );
    }

    if (
      staffNote !== undefined &&
      staffNote.length > 1000
    ) {
      throw new HttpsError(
        "invalid-argument",
        "The staff note cannot exceed 1000 characters."
      );
    }

    const appointmentRef = db
      .collection("appointments")
      .doc(appointmentId);

    try {
      await db.runTransaction(async (transaction) => {
        const appointmentSnapshot =
          await transaction.get(appointmentRef);

        if (!appointmentSnapshot.exists) {
          throw new HttpsError(
            "not-found",
            "Appointment not found."
          );
        }

        const appointment = appointmentSnapshot.data();
        const currentStatus = appointment.status;

        if (!VALID_STATUSES.includes(currentStatus)) {
          throw new HttpsError(
            "failed-precondition",
            "The appointment has an invalid status."
          );
        }

        // Allow editing a note without changing the status.
        const statusUnchanged = currentStatus === status;

        // Enforce the allowed status transition rules.
        if (
          !statusUnchanged &&
          !ALLOWED_TRANSITIONS[currentStatus].includes(status)
        ) {
          throw new HttpsError(
            "failed-precondition",
            `The appointment cannot be changed from ${currentStatus} to ${status}.`
          );
        }

        let slotRef;
        let slotSnapshot;

        // Read the slot before writing anything.
        if (status === "cancelled" && !statusUnchanged) {
          const dateKey = appointment.dateKey;
          const appointmentTime = appointment.appointmentTime;

          if (
            typeof dateKey !== "string" ||
            !/^\d{4}-\d{2}-\d{2}$/.test(dateKey) ||
            !ALLOWED_TIMES.includes(appointmentTime)
          ) {
            throw new HttpsError(
              "failed-precondition",
              "The appointment does not have valid slot information."
            );
          }

          slotRef = db
            .collection("appointment_slots")
            .doc(getSlotId(dateKey, appointmentTime));

          slotSnapshot = await transaction.get(slotRef);

          if (!slotSnapshot.exists) {
            throw new HttpsError(
              "failed-precondition",
              "The appointment slot record could not be found. The appointment was not cancelled."
            );
          }

          const bookedCount = getValidBookedCount(
            slotSnapshot.data()
          );

          if (bookedCount < 1) {
            throw new HttpsError(
              "failed-precondition",
              "The appointment slot has no bookings to release. The appointment was not cancelled."
            );
          }
        }

        const now = FieldValue.serverTimestamp();

        // Update appointment.
        transaction.update(appointmentRef, {
          status,
          staffNote: staffNote ?? appointment.staffNote ?? "",
          updatedAt: now,
        });

        // Release one slot when an appointment is cancelled.
        if (slotRef && slotSnapshot) {
          const bookedCount = getValidBookedCount(
            slotSnapshot.data()
          );

          transaction.update(slotRef, {
            bookedCount: bookedCount - 1,
            updatedAt: now,
          });
        }
      });

      return {
        success: true,
        message: "Appointment updated successfully.",
      };
    } catch (error) {
      if (error instanceof HttpsError) {
        throw error;
      }

      console.error("Appointment update error:", error);

      throw new HttpsError(
        "internal",
        "Unable to update the appointment. Please try again."
      );
    }
  }
);
