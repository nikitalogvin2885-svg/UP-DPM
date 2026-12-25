(() => {
  async function load() {
    const res = await fetch('/api/orders');
    if (!res.ok) { window.location.href = '/login'; return; }
    const orders = await res.json();
    const el = document.getElementById('ordersList');
    if (!orders.length) {
      el.innerHTML = '<div class="empty-state">Заказов нет</div>';
      return;
    }
    el.innerHTML = orders.map(o => `
      <div class="order-card">
        <h3>Заказ №${o.id} — ${o.status}</h3>
        <div class="meta">
          Дата: ${o.date || '—'} · Доставка: ${o.deliveryDate} ·
          Код: ${o.code || '—'} · Клиент: ${o.client || '—'}<br>
          Пункт: ${o.pickup || '—'}
        </div>
        <table>
          <thead><tr><th>Артикул</th><th>Название</th><th>Кол-во</th><th>Цена</th></tr></thead>
          <tbody>
            ${(o.items || []).map(i => `
              <tr>
                <td>${i.ProductArticleNumber}</td>
                <td>${i.ProductName}</td>
                <td>${i.Quantity}</td>
                <td>${Number(i.ProductCost).toFixed(2)}</td>
              </tr>`).join('')}
          </tbody>
        </table>
      </div>
    `).join('');
  }

  document.getElementById('btnLogout')?.addEventListener('click', async () => {
    await fetch('/api/logout', { method: 'POST' });
    window.location.href = '/login';
  });

  load();
})();
