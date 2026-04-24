// Wires the "Leave a review" form on reviews.html to Supabase.
// Submissions are saved with is_approved=false so an admin can moderate.
(function () {
  document.addEventListener('DOMContentLoaded', function () {
    var form = document.querySelector('form[data-supabase="reviews"]');
    if (!form) return;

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

    form.addEventListener('submit', async function (e) {
      e.preventDefault();
      e.stopImmediatePropagation();
      clearAlerts();

      var missing = false;
      form.querySelectorAll('[required]').forEach(function (f) {
        if (!f.value.trim()) { missing = true; f.style.borderColor = 'var(--danger)'; }
        else { f.style.borderColor = ''; }
      });
      if (missing) { showError('Please fill in all required fields.'); return; }

      if (!client) { showError('Reviews are temporarily unavailable.'); return; }

      var rating = parseInt(form.elements['rating'].value, 10);
      if (isNaN(rating) || rating < 1 || rating > 5) {
        showError('Please pick a rating between 1 and 5 stars.');
        return;
      }

      var payload = {
        author_name: form.elements['author_name'].value.trim(),
        author_role: (form.elements['author_role'].value || '').trim() || null,
        rating:      rating,
        body:        form.elements['body'].value.trim(),
        is_approved: false,
        is_featured: false
      };

      if (submitBtn) {
        submitBtn.disabled = true;
        submitBtn.dataset._label = submitBtn.textContent;
        submitBtn.textContent = 'Submitting…';
      }

      try {
        var res = await client.from('reviews').insert([payload]);
        if (res.error) {
          console.error('[review-form] insert error', res.error);
          showError('Could not submit review: ' + (res.error.message || 'unknown error'));
        } else {
          showOk('Thanks! Your review is pending approval and will appear once verified.');
          form.reset();
        }
      } catch (ex) {
        console.error('[review-form] exception', ex);
        showError('Network error. Please try again in a moment.');
      } finally {
        if (submitBtn) {
          submitBtn.disabled = false;
          submitBtn.textContent = submitBtn.dataset._label || 'Submit Review';
        }
      }
    }, true);
  });
})();
