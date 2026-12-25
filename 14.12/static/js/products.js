(() => {
  const user = window.CURRENT_USER;
  const isAdmin = user && user.role === 'Администратор';
  const list = document.getElementById('productsList');
  const empty = document.getElementById('emptyState');
  const countInfo = document.getElementById('countInfo');
  const searchInput = document.getElementById('searchInput');
  const mfrFilter = document.getElementById('manufacturerFilter');
  const sortSelect = document.getElementById('sortSelect');

  // cart in localStorage
  function getCart() {
    try { return JSON.parse(localStorage.getItem('cvety_cart') || '[]'); }
    catch { return []; }
  }
  function setCart(c) {
    localStorage.setItem('cvety_cart', JSON.stringify(c));
    updateCartBadge();
  }
  function updateCartBadge() {
    const badge = document.getElementById('cartBadge');
    if (!badge) return;
    const n = getCart().reduce((s, i) => s + i.quantity, 0);
    badge.textContent = n;
    badge.classList.toggle('hidden', n === 0);
  }

  function photoUrl(photo) {
    if (!photo) return '/static/img/placeholder.png';
    return `/product-img/${encodeURIComponent(photo)}`;
  }

  function esc(s) {
    if (!s) return '';
    return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
  }

  function renderCard(p) {
    const cls = p.outOfStock ? 'product-card out-of-stock' : 'product-card';
    const priceHtml = p.discount > 0
      ? `<span class="old">${p.cost.toFixed(2)}</span>${p.finalCost.toFixed(2)} ₽`
      : `${p.cost.toFixed(2)} ₽`;
    let actions = '';
    if (!p.outOfStock) {
      actions += `<button class="btn btn-accent btn-sm btn-add-cart" data-article="${esc(p.article)}">В корзину</button>`;
    }
    if (isAdmin) {
      actions += `<button class="btn btn-ghost btn-sm btn-edit" data-article="${esc(p.article)}">Изменить</button>`;
      actions += `<button class="btn btn-danger btn-sm btn-delete" data-article="${esc(p.article)}">Удалить</button>`;
    }
    return `
      <article class="${cls}" data-article="${esc(p.article)}">
        <img class="product-photo" src="${photoUrl(p.photo)}" alt=""
             onerror="this.src='/static/img/placeholder.png'" />
        <div class="product-info">
          <div class="product-name">${esc(p.name)}</div>
          <div class="product-desc">${esc(p.description)}</div>
          <div class="product-meta">
            <span>Арт: ${esc(p.article)}</span>
            <span>Производитель: ${esc(p.manufacturer)}</span>
            <span>Категория: ${esc(p.category)}</span>
            ${p.discount ? `<span>Скидка: ${p.discount}%</span>` : ''}
          </div>
        </div>
        <div class="product-side">
          <div class="product-price">${priceHtml}</div>
          <div class="product-stock">${p.outOfStock ? 'Нет в наличии' : 'На складе: ' + p.quantity}</div>
          <div class="product-actions">${actions}</div>
        </div>
      </article>`;
  }

  async function load() {
    const params = new URLSearchParams({
      search: searchInput.value.trim(),
      manufacturer: mfrFilter.value,
      sort: sortSelect.value,
    });
    const res = await fetch(`/api/products?${params}`);
    const data = await res.json();
    countInfo.textContent = `${data.shown} из ${data.total}`;
    if (!data.products.length) {
      list.innerHTML = '';
      empty.classList.remove('hidden');
    } else {
      empty.classList.add('hidden');
      list.innerHTML = data.products.map(renderCard).join('');
      bindActions();
    }
  }

  function bindActions() {
    list.querySelectorAll('.btn-add-cart').forEach(btn => {
      btn.addEventListener('click', () => {
        const article = btn.dataset.article;
        const cart = getCart();
        const exist = cart.find(i => i.article === article);
        if (exist) exist.quantity += 1;
        else cart.push({ article, quantity: 1 });
        setCart(cart);
        btn.textContent = '✓ Добавлено';
        setTimeout(() => { btn.textContent = 'В корзину'; }, 800);
      });
    });
    list.querySelectorAll('.btn-edit').forEach(btn => {
      btn.addEventListener('click', () => openEdit(btn.dataset.article));
    });
    list.querySelectorAll('.btn-delete').forEach(btn => {
      btn.addEventListener('click', async () => {
        if (!confirm('Удалить товар?')) return;
        const res = await fetch(`/api/products/${encodeURIComponent(btn.dataset.article)}`, { method: 'DELETE' });
        const data = await res.json();
        if (!res.ok) { alert(data.error || 'Ошибка'); return; }
        load();
      });
    });
  }

  // filters realtime
  let t = null;
  searchInput.addEventListener('input', () => { clearTimeout(t); t = setTimeout(load, 200); });
  mfrFilter.addEventListener('change', load);
  sortSelect.addEventListener('change', load);

  // manufacturers
  async function loadMfr() {
    const res = await fetch('/api/manufacturers');
    const list = await res.json();
    mfrFilter.innerHTML = '<option value="all">Все производители</option>' +
      list.map(m => `<option value="${esc(m)}">${esc(m)}</option>`).join('');
  }

  // admin form
  const modal = document.getElementById('modalProduct');
  const form = document.getElementById('productForm');

  function openModal() { modal.classList.remove('hidden'); }
  function closeModal() { modal.classList.add('hidden'); }

  document.querySelectorAll('[data-close]').forEach(b => {
    b.addEventListener('click', closeModal);
  });
  modal?.querySelector('.modal-backdrop')?.addEventListener('click', closeModal);

  document.getElementById('btnAddProduct')?.addEventListener('click', () => {
    document.getElementById('modalProductTitle').textContent = 'Добавить товар';
    document.getElementById('formMode').value = 'add';
    form.reset();
    document.getElementById('formArticle').readOnly = false;
    document.getElementById('formUnit').value = 'шт.';
    openModal();
  });

  async function openEdit(article) {
    const res = await fetch(`/api/products/${encodeURIComponent(article)}`);
    if (!res.ok) return;
    const p = await res.json();
    document.getElementById('modalProductTitle').textContent = 'Редактировать товар';
    document.getElementById('formMode').value = 'edit';
    document.getElementById('formArticle').value = p.ProductArticleNumber;
    document.getElementById('formArticle').readOnly = true;
    document.getElementById('formName').value = p.ProductName;
    document.getElementById('formCategory').value = p.ProductCategory;
    document.getElementById('formManufacturer').value = p.ProductManufacturer;
    document.getElementById('formSupplier').value = p.ProductSupplier || '';
    document.getElementById('formUnit').value = p.ProductUnit || 'шт.';
    document.getElementById('formCost').value = p.ProductCost;
    document.getElementById('formQuantity').value = p.ProductQuantityInStock;
    document.getElementById('formDiscount').value = p.ProductDiscountAmount || 0;
    document.getElementById('formMaxDiscount').value = p.ProductMaxDiscount || 0;
    document.getElementById('formPhoto').value = p.ProductPhoto || '';
    document.getElementById('formDescription').value = p.ProductDescription || '';
    openModal();
  }

  form?.addEventListener('submit', async (e) => {
    e.preventDefault();
    const mode = document.getElementById('formMode').value;
    const payload = {
      article: document.getElementById('formArticle').value.trim(),
      name: document.getElementById('formName').value.trim(),
      category: document.getElementById('formCategory').value,
      manufacturer: document.getElementById('formManufacturer').value.trim(),
      supplier: document.getElementById('formSupplier').value.trim() || null,
      unit: document.getElementById('formUnit').value.trim() || 'шт.',
      cost: parseFloat(document.getElementById('formCost').value),
      quantity: parseInt(document.getElementById('formQuantity').value, 10),
      discount: parseInt(document.getElementById('formDiscount').value, 10) || 0,
      maxDiscount: parseInt(document.getElementById('formMaxDiscount').value, 10) || 0,
      photo: document.getElementById('formPhoto').value.trim() || null,
      description: document.getElementById('formDescription').value.trim(),
    };
    if (payload.cost < 0 || payload.quantity < 0) {
      alert('Стоимость и количество не могут быть отрицательными');
      return;
    }
    const url = mode === 'edit'
      ? `/api/products/${encodeURIComponent(payload.article)}`
      : '/api/products';
    const method = mode === 'edit' ? 'PUT' : 'POST';
    const res = await fetch(url, {
      method, headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    });
    const data = await res.json();
    if (!res.ok) { alert(data.error || 'Ошибка'); return; }
    closeModal();
    load();
  });

  document.getElementById('btnLogout')?.addEventListener('click', async () => {
    await fetch('/api/logout', { method: 'POST' });
    window.location.href = '/login';
  });

  // init
  loadMfr().then(load);
  updateCartBadge();
})();
