// Wires the contact form on contact.html to Supabase.
// Uses the Supabase JS client loaded from a CDN in contact.html.
(function () {
  document.addEventListener('DOMContentLoaded', function () {
    var form = document.querySelector('form[data-form][data-supabase="contact_messages"]');
    if (!form) return;

    var cfg = window.SUPABASE_CONFIG || {};
    if (!window.supabase || !cfg.url || !cfg.anonKey ||
        cfg.url.indexOf('YOUR-PROJECT-REF') !== -1) {
      console.warn('[contact-form] Supabase not configured. Update assets/js/supabase-config.js.');
    }

    var client = (window.supabase && cfg.url && cfg.anonKey)
      ? window.supabase.createClient(cfg.url, cfg.anonKey)
      : null;

    var ok = form.querySelector('.alert-success');
    var err = form.querySelector('.alert-error');
    var submitBtn = form.querySelector('button[type="submit"]');

    function showError(msg) {
      if (err) { err.textContent = msg; err.classList.add('show'); }
    }
    function showOk(msg) {
      if (ok) { ok.textContent = msg; ok.classList.add('show'); }
    }
    function clearAlerts() {
      if (ok) ok.classList.remove('show');
      if (err) err.classList.remove('show');
    }

    // Replace the generic submit handler with a Supabase-aware one.
    // We add our listener in the capture phase and stopImmediatePropagation
    // to prevent the demo handler in main.js from also running.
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
      if (missing) {
        showError('Please fill in all required fields.');
        return;
      }

      if (!client) {
        showError('Messaging is temporarily unavailable. Please email or call us.');
        return;
      }

      var payload = {
        name:    form.elements['name'].value.trim(),
        email:   form.elements['email'].value.trim(),
        phone:   (form.elements['phone'].value || '').trim() || null,
        subject: (form.elements['subject'].value || '').trim() || null,
        message: form.elements['message'].value.trim()
      };

      if (submitBtn) { submitBtn.disabled = true; submitBtn.dataset._label = submitBtn.textContent; submitBtn.textContent = 'Sending…'; }

      try {
        var res = await client.from('contact_messages').insert([payload]);
        if (res.error) {
          console.error('[contact-form] insert error', res.error);
          showError('Sorry — we couldn\u2019t send your message. Please try again or email us directly.');
        } else {
          showOk('Thanks! We received your message and will be in touch shortly.');
          form.reset();
        }
      } catch (ex) {
        console.error('[contact-form] exception', ex);
        showError('Network error. Please try again in a moment.');
      } finally {
        if (submitBtn) { submitBtn.disabled = false; submitBtn.textContent = submitBtn.dataset._label || 'Send Message'; }
      }
    }, true); // capture phase so this runs before main.js's handler
  });
})();
