// Wires the booking form on booking.html to Supabase.
// Looks up service_id from the slug, generates a booking reference,
// and inserts directly into the (denormalised) bookings table.
(function () {
  document.addEventListener('DOMContentLoaded', function () {
    var form = document.querySelector('form[data-form]');
    if (!form || !document.getElementById('b-service')) return; // booking page only

    var cfg = window.SUPABASE_CONFIG || {};
    var client = (window.supabase && cfg.url && cfg.anonKey)
      ? window.supabase.createClient(cfg.url, cfg.anonKey)
      : null;

    var ok        = form.querySelector('.alert-success');
    var err       = form.querySelector('.alert-error');
    var submitBtn = form.querySelector('button[type="submit"]');

    function showError(msg) { if (err) { err.textContent = msg; err.classList.add('show'); } }
    function showOk(msg)    { if (ok)  { ok.textContent  = msg; ok.classList.add('show');  } }
    function clearAlerts()  { if (ok) ok.classList.remove('show'); if (err) err.classList.remove('show'); }

    function genReference() {
      var alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
      var out = 'BK-';
      for (var i = 0; i < 8; i++) out += alphabet[Math.floor(Math.random() * alphabet.length)];
      return out;
    }

    // Parse "Model & Year" into separate model + year fields.
    function splitModelYear(raw) {
      var s = (raw || '').trim();
      if (!s) return { model: null, year: null };
      var m = s.match(/(.*?)(?:\s+(\d{4}))?$/);
      var model = (m[1] || s).trim() || null;
      var year  = m[2] ? parseInt(m[2], 10) : null;
      return { model: model, year: year };
    }

    form.addEventListener('submit', async function (e) {
      e.preventDefault();
      e.stopImmediatePropagation();
      clearAlerts();

      // Required-field validation
      var missing = false;
      form.querySelectorAll('[required]').forEach(function (f) {
        if (!f.value.trim()) { missing = true; f.style.borderColor = 'var(--danger)'; }
        else { f.style.borderColor = ''; }
      });
      if (missing) { showError('Please fill in all required fields.'); return; }

      if (!client) {
        showError('Booking is temporarily unavailable. Please call us instead.');
        return;
      }

      if (submitBtn) {
        submitBtn.disabled = true;
        submitBtn.dataset._label = submitBtn.textContent;
        submitBtn.textContent = 'Submitting…';
      }

      try {
        // Look up service_id from the chosen slug.
        var slug = form.elements['service'].value;
        var svcRes = await client.from('services').select('id').eq('slug', slug).single();
        if (svcRes.error || !svcRes.data) {
          console.error('[booking-form] service lookup failed', svcRes.error);
          showError('That service is no longer available. Please choose another.');
          return;
        }

        var modelYear = splitModelYear(form.elements['model'] ? form.elements['model'].value : '');

        var payload = {
          reference:      genReference(),
          service_id:     svcRes.data.id,
          status:         'pending',
          preferred_date: form.elements['preferred_date'].value,
          notes:          (form.elements['notes'].value || '').trim() || null,
          customer_name:  form.elements['name'].value.trim(),
          customer_email: form.elements['email'].value.trim(),
          customer_phone: (form.elements['phone'].value || '').trim() || null,
          vehicle_make:   (form.elements['make']  ? form.elements['make'].value.trim()  : '') || null,
          vehicle_model:  modelYear.model,
          vehicle_year:   modelYear.year,
          license_plate:  (form.elements['vin']   ? form.elements['vin'].value.trim()   : '') || null
        };

        var ins = await client.from('bookings').insert([payload]);
        if (ins.error) {
          console.error('[booking-form] insert error', ins.error);
          showError('Sorry — we couldn’t save your booking. ' + (ins.error.message || ''));
        } else {
          showOk('Booking received! Your reference is ' + payload.reference + '. We’ll be in touch within the hour to confirm.');
          form.reset();
        }
      } catch (ex) {
        console.error('[booking-form] exception', ex);
        showError('Network error. Please try again in a moment.');
      } finally {
        if (submitBtn) {
          submitBtn.disabled = false;
          submitBtn.textContent = submitBtn.dataset._label || 'Request Booking';
        }
      }
    }, true); // capture phase, runs before main.js's demo handler
  });
})();
