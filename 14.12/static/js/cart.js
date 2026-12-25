(() => {
  function getCart() {
    try { return JSON.parse(localStorage.getItem('cvety_cart') || '[]'); }
    catch { return []; }
  }
  function setCart(c) { localStorage.setItem('cvety_cart', JSON.stringify(c)); }

  const cartItems = document.getElementById('cartItems');
  const cartEmpty = document.getElementById('cartEmpty');
  const orderForm = document.getElementById('orderForm');
  const orderSuccess = document.getElementById('orderSuccess');
  const pickupSelect = document.getElementById('pickupSelect');
  const orderTotal = document.getElementById('orderTotal');

  let productsCache = {};

  async function loadProducts() {
    const res = await fetch('/api/products');
    const data = await res.json();
    data.products.forEach(p => { productsCache[p.article] = p; });
  }

  async function loadPoints() {
    const res = await fetch('/api/pickup-points');
    const points = await res.json();
    pickupSelect.innerHTML = '<option value="">— выберите пункт —</option>' +
      points.map(p => `<option value="${p.id}">${p.address}</option>`).join('');
  }

  function render() {
    const cart = getCart();
    if (!cart.length) {
      cartItems.innerHTML = '';
      cartEmpty.classList.remove('hidden');
      orderForm.classList.add('hidden');
      return;
    }
    cartEmpty.classList.add('hidden');
    orderForm.classList.remove('hidden');

    let total = 0;
    cartItems.innerHTML = cart.map(item => {
      const p = productsCache[item.article];
      if (!p) return '';
      const sum = p.finalCost * item.quantity;
      total += sum;
      return `
        <div class="cart-item" data-article="${item.article}">
          <img src="${p.photo ? '/product-img/' + encodeURIComponent(p.photo) : '/static/img/placeholder.png'}"
               onerror="this.src='/static/img/placeholder.png'" />
          <div class="cart-item-info">
            <strong>${p.name}</strong><br>
            <small>${p.finalCost.toFixed(2)} ₽ × </small>
            <input type="number" class="cart-item-qty" min="1" max="${p.quantity}" value="${item.quantity}" data-article="${item.article}" />
            <small> = ${sum.toFixed(2)} ₽</small>
          </div>
          <button class="btn btn-danger btn-sm btn-remove" data-article="${item.article}">✕</button>
        </div>`;
    }).join('');
    orderTotal.textContent = total.toFixed(2);

    cartItems.querySelectorAll('.cart-item-qty').forEach(inp => {
      inp.addEventListener('change', () => {
        const cart = getCart();
        const it = cart.find(i => i.article === inp.dataset.article);
        if (it) {
          it.quantity = Math.max(1, parseInt(inp.value, 10) || 1);
          setCart(cart);
          render();
        }
      });
    });
    cartItems.querySelectorAll('.btn-remove').forEach(btn => {
      btn.addEventListener('click', () => {
        setCart(getCart().filter(i => i.article !== btn.dataset.article));
        render();
      });
    });
  }

  document.getElementById('btnPlaceOrder').addEventListener('click', async () => {
    const cart = getCart();
    const pointId = pickupSelect.value;
    if (!pointId) { alert('Выберите пункт выдачи'); return; }
    if (!cart.length) return;

    const res = await fetch('/api/orders', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        items: cart,
        pickupPointId: parseInt(pointId, 10),
        clientFio: document.getElementById('clientFio').value.trim() || null,
      }),
    });
    const data = await res.json();
    if (!res.ok) { alert(data.error || 'Ошибка'); return; }

    setCart([]);
    orderForm.classList.add('hidden');
    cartItems.innerHTML = '';
    orderSuccess.classList.remove('hidden');
    document.getElementById('successId').textContent = data.orderId;
    document.getElementById('successCode').textContent = data.code;
    document.getElementById('successDate').textContent = data.deliveryDate;
  });

  loadProducts().then(() => { loadPoints(); render(); });
})();
