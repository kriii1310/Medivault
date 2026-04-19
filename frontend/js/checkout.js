/* ============================================================
   CHECKOUT.JS  —  MediVault Pharma
   ============================================================ */

let _coStep = 1;
let _payMethod = '';
let _upiApp = 'gpay';
let _orderData = {};

function checkout() {
  if (!currentUser) {
    showToast('Please login to checkout', 'warning');
    openModal('loginModal');
    return;
  }
  if (!cart || cart.length === 0) {
    showToast('Your cart is empty!', 'warning');
    return;
  }
  const nameEl  = document.getElementById('coName');
  const emailEl = document.getElementById('coEmail');
  if (nameEl  && currentUser.name)  nameEl.value  = currentUser.name;
  if (emailEl && currentUser.email) emailEl.value = currentUser.email;
  goToStep(1);
  openModal('checkoutModal');
}

function goToStep(n) {
  _coStep = n;
  [1, 2, 3].forEach(i => {
    const el = document.getElementById('coStep' + i);
    if (el) el.style.display = (i === n) ? 'block' : 'none';
    const dot  = document.getElementById('coStepDot' + i);
    const line = document.getElementById('coLine' + i);
    if (dot) {
      dot.classList.toggle('active',    i <= n);
      dot.classList.toggle('completed', i < n);
    }
    if (line && i < 3) line.classList.toggle('active', i < n);
  });
}

function goToPaymentStep() {
  if (!validateDelivery()) return;
  const totals = calcTotals();
  const el = document.getElementById('coTotalDisplay');
  if (el) el.textContent = '₹' + totals.grand.toFixed(2);
  goToStep(2);
}

function goToConfirmStep() {
  if (!validatePayment()) return;
  buildReviewPanel();
  goToStep(3);
}

function validateDelivery() {
  let ok = true;
  const rules = [
    { id: 'coName',    errId: 'coNameError',    msg: 'Full name is required',           test: v => v.trim().length >= 2 },
    { id: 'coPhone',   errId: 'coPhoneError',   msg: 'Enter a valid 10-digit number',   test: v => /^[6-9]\d{9}$/.test(v.replace(/\D/g,'').slice(-10)) },
    { id: 'coAddress', errId: 'coAddressError', msg: 'Address is required',             test: v => v.trim().length >= 5 },
    { id: 'coCity',    errId: 'coCityError',    msg: 'City is required',                test: v => v.trim().length >= 2 },
    { id: 'coPincode', errId: 'coPincodeError', msg: 'Enter valid 6-digit pin code',    test: v => /^\d{6}$/.test(v.trim()) },
  ];
  rules.forEach(({ id, errId, msg, test }) => {
    const input = document.getElementById(id);
    const errEl = document.getElementById(errId);
    if (!input || !errEl) return;
    if (!test(input.value || '')) {
      input.classList.add('error');
      errEl.textContent = msg;
      errEl.classList.add('visible');
      ok = false;
    } else {
      input.classList.remove('error');
      errEl.classList.remove('visible');
    }
  });
  if (!ok) showToast('Please fill all required delivery fields', 'warning');
  return ok;
}

function validatePayment() {
  const errEl = document.getElementById('payMethodError');
  if (!_payMethod) {
    if (errEl) { errEl.textContent = 'Please select a payment method'; errEl.classList.add('visible'); }
    showToast('Please select a payment method', 'warning');
    return false;
  }
  if (errEl) errEl.classList.remove('visible');
  if (_payMethod === 'netbanking') {
    const bank = document.getElementById('bankSelect')?.value;
    if (!bank) { showToast('Please select your bank', 'warning'); return false; }
  }
  return true;
}

function selectPayMethod(method) {
  _payMethod = method;
  const errEl = document.getElementById('payMethodError');
  if (errEl) errEl.classList.remove('visible');
  ['upiDetail','codDetail','netDetail'].forEach(id => {
    const el = document.getElementById(id);
    if (el) el.style.display = 'none';
  });
  ['payOptUpi','payOptCod','payOptNet'].forEach(id => {
    document.getElementById(id)?.classList.remove('selected');
  });
  const detailMap = { upi: 'upiDetail', cod: 'codDetail', netbanking: 'netDetail' };
  const cardMap   = { upi: 'payOptUpi', cod: 'payOptCod', netbanking: 'payOptNet' };
  const detail = document.getElementById(detailMap[method]);
  if (detail) detail.style.display = 'block';
  document.getElementById(cardMap[method])?.classList.add('selected');
}

function selectUpiApp(btn, app) {
  _upiApp = app;
  document.querySelectorAll('.upi-app-btn').forEach(b => b.classList.remove('active'));
  btn.classList.add('active');
}

function calcTotals() {
  // ✅ parseFloat ensures price/qty are numbers even if stored as strings
  const subtotal = cart.reduce((s, i) => s + (parseFloat(i.price) || 0) * (parseInt(i.qty) || 1), 0);
  const shipping = subtotal > 500 ? 0 : 50;
  const gst      = subtotal * 0.18;
  const codFee   = (_payMethod === 'cod' && subtotal < 500) ? 10 : 0;
  const grand    = subtotal + shipping + gst + codFee;
  return { subtotal, shipping, gst, codFee, grand };
}

/* ─────────────────────────────────────────────────────────────
   BUILD REVIEW PANEL  ✅ FIXED — shows real images in items
───────────────────────────────────────────────────────────── */
function buildReviewPanel() {
  // Delivery
  const delivEl = document.getElementById('reviewDelivery');
  if (delivEl) {
    const name    = document.getElementById('coName')?.value    || '';
    const phone   = document.getElementById('coPhone')?.value   || '';
    const address = document.getElementById('coAddress')?.value || '';
    const city    = document.getElementById('coCity')?.value    || '';
    const state   = document.getElementById('coState')?.value   || '';
    const pin     = document.getElementById('coPincode')?.value || '';
    delivEl.innerHTML = `
      <div class="review-info-row"><span>👤</span> <strong>${name}</strong></div>
      <div class="review-info-row"><span>📱</span> ${phone}</div>
      <div class="review-info-row"><span>📍</span> ${address}, ${city}${state ? ', ' + state : ''} – ${pin}</div>`;
  }

  // Payment
  const payEl = document.getElementById('reviewPayment');
  if (payEl) {
    const payLabels = { upi: `⚡ UPI (${_upiApp.toUpperCase()})`, cod: '💵 Cash on Delivery', netbanking: '🏦 Net Banking' };
    const bankInfo  = _payMethod === 'netbanking' ? ' – ' + (document.getElementById('bankSelect')?.value || '') : '';
    const upiInfo   = _payMethod === 'upi' && document.getElementById('upiId')?.value
                      ? ` (${document.getElementById('upiId').value})` : '';
    payEl.innerHTML = `<div class="review-info-row"><span>${payLabels[_payMethod]}${bankInfo}${upiInfo}</span></div>`;
  }

  // ✅ Items — real image OR emoji fallback
  const itemsEl = document.getElementById('reviewItems');
  const countEl = document.getElementById('reviewItemCount');
  if (itemsEl) {
    itemsEl.innerHTML = cart.map(item => `
      <div class="review-item" style="display:flex;align-items:center;gap:12px;padding:10px 0;border-bottom:1px solid #f1f5f9;">

        <!-- Image box -->
        <div style="width:52px;height:52px;border-radius:10px;overflow:hidden;
                    background:#f8fafc;display:flex;align-items:center;
                    justify-content:center;flex-shrink:0;border:1px solid #e2e8f0;">
          ${item.imageUrl
            ? `<img src="${item.imageUrl}"
                    alt="${(item.name || '').replace(/"/g, '')}"
                    style="width:52px;height:52px;object-fit:cover;"
                    onerror="this.outerHTML='<span style=font-size:26px>${item.emoji || '💊'}</span>'">`
            : `<span style="font-size:26px;">${item.emoji || '💊'}</span>`
          }
        </div>

        <!-- Name + qty -->
        <div style="flex:1;min-width:0;">
          <strong style="font-size:0.88rem;color:var(--c1);display:block;
                         white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">
            ${item.name}
          </strong>
          <p style="font-size:0.78rem;color:var(--text-light);margin:2px 0 0;">
            Qty: ${parseInt(item.qty)||1} × ₹${parseFloat(item.price).toFixed(2)}
          </p>
        </div>

        <!-- Price -->
        <strong style="color:var(--c3);font-size:0.9rem;flex-shrink:0;">
          ₹${((parseFloat(item.price)||0) * (parseInt(item.qty)||1)).toFixed(2)}
        </strong>
      </div>
    `).join('');
  }
  if (countEl) countEl.textContent = cart.reduce((s, i) => s + i.qty, 0);

  // Totals
  const t = calcTotals();
  const fmt    = v => '₹' + v.toFixed(2);
  const setTxt = (id, val) => { const el = document.getElementById(id); if (el) el.textContent = val; };
  setTxt('revSubtotal',   fmt(t.subtotal));
  setTxt('revShipping',   t.shipping === 0 ? '🎉 FREE' : fmt(t.shipping));
  setTxt('revGst',        fmt(t.gst));
  setTxt('revGrandTotal', fmt(t.grand));
  const codRow = document.getElementById('revCodRow');
  if (codRow) codRow.style.display = t.codFee > 0 ? 'flex' : 'none';
  setTxt('revCodFee', fmt(t.codFee));
}

/* ─────────────────────────────────────────────────────────────
   PLACE ORDER
───────────────────────────────────────────────────────────── */
async function placeOrder() {
  const btn = document.getElementById('placeOrderBtn');
  if (btn) { btn.disabled = true; btn.textContent = '⏳ Placing Order...'; }

  const t = calcTotals();
  const orderPayload = {
    items: cart.map(i => ({ productId: i.id, productName: i.name, qty: i.qty, unitPrice: i.price, totalPrice: i.price * i.qty })),
    delivery: {
      name:    document.getElementById('coName')?.value,
      phone:   document.getElementById('coPhone')?.value,
      email:   document.getElementById('coEmail')?.value,
      address: document.getElementById('coAddress')?.value,
      city:    document.getElementById('coCity')?.value,
      state:   document.getElementById('coState')?.value,
      pincode: document.getElementById('coPincode')?.value,
    },
    payment: {
      method: _payMethod,
      upiApp: _payMethod === 'upi' ? _upiApp : null,
      upiId:  _payMethod === 'upi' ? document.getElementById('upiId')?.value : null,
      bank:   _payMethod === 'netbanking' ? document.getElementById('bankSelect')?.value : null,
    },
    pricing: { subtotal: t.subtotal, shipping: t.shipping, gst: t.gst, codFee: t.codFee, grandTotal: t.grand }
  };

  try {
    const token = typeof getToken === 'function' ? getToken() : localStorage.getItem('mv_token');
    const res = await fetch(`${API_BASE}/orders`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', ...(token ? { 'Authorization': `Bearer ${token}` } : {}) },
      body: JSON.stringify(orderPayload)
    });
    if (res.ok) {
      const data = await res.json();
      _orderData = data.data || data;
      onOrderSuccess(_orderData);
    } else {
      simulateOrderSuccess(orderPayload);
    }
  } catch (err) {
    simulateOrderSuccess(orderPayload);
  }
}

function simulateOrderSuccess(payload) {
  const fakeOrder = {
    orderId: 'MV' + Date.now().toString().slice(-6),
    status: 'CONFIRMED',
    delivery: payload.delivery,
    payment: payload.payment,
    pricing: payload.pricing,
    items: payload.items,
    estimatedDelivery: getEstimatedDate(),
  };
  onOrderSuccess(fakeOrder);
}

function onOrderSuccess(order) {
  cart = [];
  saveCart();
  updateCartBadge();
  if (typeof renderCart === 'function') renderCart();
  closeModal('checkoutModal');

  const orderId  = order.orderId || order.id || ('MV' + Date.now().toString().slice(-6));
  const delivery = order.delivery || {};
  const payment  = order.payment  || {};

  const setTxt = (id, val) => { const el = document.getElementById(id); if (el) el.textContent = val; };
  setTxt('successOrderId',    '#' + orderId);
  setTxt('estimatedDelivery', order.estimatedDelivery || getEstimatedDate());

  const emailEl = document.getElementById('confirmEmail');
  if (emailEl) emailEl.textContent = delivery.email ? `Sent to ${delivery.email}` : 'Check your email';

  const payBadge = document.getElementById('successPayBadge');
  if (payBadge) {
    const pLabels = { upi: `⚡ UPI – ${(payment.upiApp||'').toUpperCase()}`, cod: '💵 Cash on Delivery', netbanking: '🏦 Net Banking' };
    payBadge.textContent = '💳 Payment: ' + (pLabels[payment.method] || payment.method || 'COD');
  }

  saveOrderToHistory({ ...order, orderId, placedAt: new Date().toISOString() });
  openModal('orderSuccessModal');

  const btn = document.getElementById('placeOrderBtn');
  if (btn) { btn.disabled = false; btn.innerHTML = '🎉 Place Order'; }
}

function getEstimatedDate() {
  const d = new Date();
  d.setDate(d.getDate() + (_payMethod === 'cod' ? 5 : 3));
  return d.toLocaleDateString('en-IN', { weekday: 'long', day: 'numeric', month: 'long' });
}

function saveOrderToHistory(order) {
  try {
    const orders = JSON.parse(localStorage.getItem('mv_orders') || '[]');
    orders.unshift(order);
    localStorage.setItem('mv_orders', JSON.stringify(orders.slice(0, 50)));
  } catch (e) {}
}

function viewOrders() {
  closeModal('orderSuccessModal');
  window.location.href = 'orders.html';
}

document.addEventListener('DOMContentLoaded', () => {
  ['coName','coPhone','coAddress','coCity','coPincode'].forEach(id => {
    const el = document.getElementById(id);
    if (!el) return;
    el.addEventListener('input', () => {
      el.classList.remove('error');
      const errMap = { coName: 'coNameError', coPhone: 'coPhoneError', coAddress: 'coAddressError', coCity: 'coCityError', coPincode: 'coPincodeError' };
      const errEl = document.getElementById(errMap[id]);
      if (errEl) errEl.classList.remove('visible');
    });
  });
  const pin = document.getElementById('coPincode');
  if (pin) pin.addEventListener('input', () => { pin.value = pin.value.replace(/\D/g,'').slice(0,6); });
  const phone = document.getElementById('coPhone');
  if (phone) phone.addEventListener('input', () => { phone.value = phone.value.replace(/[^\d\s\+\-]/g,''); });
});
