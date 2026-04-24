// Replaces the static review grid on reviews.html with the latest
// approved reviews from Supabase. Falls back to the hardcoded
// HTML when Supabase isn't reachable.
(function () {
  document.addEventListener('DOMContentLoaded', function () {
    var grid = document.querySelector('.review-grid');
    if (!grid) return;

    var cfg = window.SUPABASE_CONFIG || {};
    if (!window.supabase || !cfg.url || !cfg.anonKey) return;

    var client = window.supabase.createClient(cfg.url, cfg.anonKey);

    client.from('reviews')
      .select('*')
      .eq('is_approved', true)
      .order('created_at', { ascending: false })
      .limit(12)
      .then(function (res) {
        if (res.error || !Array.isArray(res.data) || res.data.length === 0) {
          if (res.error) console.warn('[reviews-list] fetch failed, keeping fallback', res.error);
          return; // keep static fallback
        }

        var html = res.data.map(function (r) {
          var stars = '★'.repeat(Math.max(0, Math.min(5, r.rating || 0)));
          return ''
            + '<div class="review">'
            + '  <div class="stars">' + stars + '</div>'
            + '  <p>"' + escapeHtml(r.body) + '"</p>'
            + '  <div class="who">' + escapeHtml(r.author_name) + '</div>'
            + (r.author_role ? '  <div class="role">' + escapeHtml(r.author_role) + '</div>' : '')
            + '</div>';
        }).join('');

        grid.innerHTML = html;
      });

    function escapeHtml(s) {
      return String(s == null ? '' : s)
        .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;').replace(/'/g, '&#39;');
    }
  });
})();
