// Shared site scripts
document.addEventListener('DOMContentLoaded', function () {
  // Mobile nav toggle
  var toggle = document.querySelector('.nav-toggle');
  var links = document.querySelector('.nav-links');
  if (toggle && links) {
    toggle.addEventListener('click', function () {
      links.classList.toggle('open');
    });
  }

  // Highlight active nav link
  var path = (location.pathname.split('/').pop() || 'index.html').toLowerCase();
  document.querySelectorAll('.nav-links a').forEach(function (a) {
    var href = (a.getAttribute('href') || '').toLowerCase();
    if (href === path || (path === '' && href === 'index.html')) {
      a.classList.add('active');
    }
  });

  // Simple client-side form handler (demo — real form would POST to backend)
  document.querySelectorAll('form[data-form]').forEach(function (form) {
    form.addEventListener('submit', function (e) {
      e.preventDefault();
      var ok = form.querySelector('.alert-success');
      var err = form.querySelector('.alert-error');
      if (ok) ok.classList.remove('show');
      if (err) err.classList.remove('show');

      // Basic required-field validation
      var missing = false;
      form.querySelectorAll('[required]').forEach(function (f) {
        if (!f.value.trim()) { missing = true; f.style.borderColor = 'var(--danger)'; }
        else { f.style.borderColor = ''; }
      });
      if (missing) {
        if (err) { err.textContent = 'Please fill in all required fields.'; err.classList.add('show'); }
        return;
      }

      // Demo: pretend we submitted
      if (ok) {
        ok.textContent = 'Thanks! We received your request and will be in touch shortly.';
        ok.classList.add('show');
      }
      form.reset();
    });
  });
});
