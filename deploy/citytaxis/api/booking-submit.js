(function () {
  function makeBookingId() {
    if (window.crypto && typeof window.crypto.randomUUID === "function") {
      return window.crypto.randomUUID();
    }

    var bytes = new Uint8Array(16);
    if (window.crypto && typeof window.crypto.getRandomValues === "function") {
      window.crypto.getRandomValues(bytes);
      return Array.prototype.map
        .call(bytes, function (byte) {
          return byte.toString(16).padStart(2, "0");
        })
        .join("");
    }
    return Date.now().toString(36) + Math.random().toString(36).slice(2);
  }

  function payloadFingerprint(payload) {
    var stablePayload = {};
    Object.keys(payload)
      .filter(function (key) {
        return key.charAt(0) !== "_";
      })
      .sort()
      .forEach(function (key) {
        stablePayload[key] = payload[key];
      });
    return JSON.stringify(stablePayload);
  }

  function clearNotice(form) {
    var notice = form && form.querySelector(".booking-submit-error");
    if (notice) notice.remove();
  }

  function showFailure(form) {
    if (!form) return;
    clearNotice(form);

    var notice = document.createElement("p");
    notice.className = "booking-submit-error";
    notice.setAttribute("role", "alert");
    notice.style.cssText = "margin:12px 0;color:#fecaca;font-size:14px;line-height:1.6";
    notice.appendChild(
      document.createTextNode(
        "Nous n’avons pas pu confirmer l’enregistrement. Vos informations sont conservées dans le formulaire. Réessayez ou contactez-nous au ",
      ),
    );

    var phone = document.createElement("a");
    phone.href = "tel:+41787194444";
    phone.textContent = "+41 78 719 44 44";
    phone.style.color = "#e8c88a";
    notice.appendChild(phone);
    notice.appendChild(document.createTextNode(" ou par "));

    var whatsapp = document.createElement("a");
    whatsapp.href = "https://wa.me/41787194444";
    whatsapp.target = "_blank";
    whatsapp.rel = "noopener";
    whatsapp.textContent = "WhatsApp";
    whatsapp.style.color = "#e8c88a";
    notice.appendChild(whatsapp);
    notice.appendChild(document.createTextNode("."));
    form.appendChild(notice);
  }

  window.submitBookingEmail = function (button, payload, onSuccess, leadType) {
    if (!button || button.dataset.emailSubmitting === "true") return;
    var form = button.closest("form");
    if (!form) return;

    clearNotice(form);
    var originalText = button.textContent;
    var fingerprint = payloadFingerprint(payload);
    if (form.dataset.bookingFingerprint !== fingerprint) {
      form.dataset.bookingFingerprint = fingerprint;
      form.dataset.bookingId = makeBookingId();
    }
    payload._idempotencyKey = form.dataset.bookingId;
    button.dataset.emailSubmitting = "true";
    button.setAttribute("aria-disabled", "true");
    button.setAttribute("aria-busy", "true");
    button.textContent = "Envoi…";

    window.dataLayer = window.dataLayer || [];
    window.dataLayer.push({
      event: "generate_lead",
      lead_type: leadType,
      method: "email",
    });

    var controller = new AbortController();
    var timeout = window.setTimeout(function () {
      controller.abort();
    }, 8000);

    fetch("/api/submit.php", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Accept: "application/json",
      },
      body: JSON.stringify(payload),
      signal: controller.signal,
    })
      .then(function (response) {
        return response.json().then(function (result) {
          if (!response.ok || !result || result.ok !== true || result.saved !== true) {
            throw new Error("Booking was not saved.");
          }
          return result;
        });
      })
      .then(function (result) {
        clearNotice(form);
        delete form.dataset.bookingId;
        delete form.dataset.bookingFingerprint;
        onSuccess(result);
      })
      .catch(function () {
        showFailure(form);
      })
      .finally(function () {
        window.clearTimeout(timeout);
        delete button.dataset.emailSubmitting;
        button.removeAttribute("aria-disabled");
        button.removeAttribute("aria-busy");
        button.textContent = originalText;
      });
  };
})();
