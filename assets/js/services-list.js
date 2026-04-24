// Replaces the static service cards on services.html with a live
// fetch from Supabase. The static HTML serves as a fallback for
// when Supabase isn't reachable / configured.
(function () {
  document.addEventListener('DOMContentLoaded', function () {
    var grid = document.querySelector('.services-list');
    if (!grid) return;

    var cfg = window.SUPABASE_CONFIG || {};
    if (!window.supabase || !cfg.url || !cfg.anonKey) return; // keep static fallback

    var client = window.supabase.createClient(cfg.url, cfg.anonKey);

    client.from('services')
      .select('*')
      .eq('is_active', true)
      .order('sort_order', { ascending: true })
      .then(function (res) {
        if (res.error || !Array.isArray(res.data) || res.data.length === 0) {
          if (res.error) console.warn('[services-list] fetch failed, keeping fallback', res.error);
          return; // keep the static HTML
        }

        var html = res.data.map(function (s) {
          var price = (s.price_from === null || typeof s.price_from === 'undefined')
            ? 'Custom pricing'
            : 'From $' + Number(s.price_from).toFixed(0);
          var ctaHref  = s.slug === 'fleet' ? 'contact.html' : ('booking.html?service=' + encodeURIComponent(s.slug));
          var ctaLabel = s.slug === 'fleet' ? 'Request a quote' : 'Book this';
          return ''
            + '<div class="card">'
            + '  <div class="icon">' + (s.icon || '🔧') + '</div>'
            + '  <h3>' + escapeHtml(s.name) + '</h3>'
            + '  <p>' + escapeHtml(s.description) + '</p>'
            + '  <div class="price">' + price + '</div>'
            + '  <a href="' + ctaHref + '" class="btn btn-primary">' + ctaLabel + '</a>'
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
