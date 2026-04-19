/* ============================================================
   MEDIVAULT PHARMA - Main JavaScript
   ============================================================ */

// ============ CONFIG ============
const API_BASE = 'http://localhost:8080/api';

// ============ STATE ============
let cart = JSON.parse(localStorage.getItem('mv_cart') || '[]');
let currentUser = JSON.parse(localStorage.getItem('mv_user') || 'null');
let otpTimer = null;

// ============ INIT ============
document.addEventListener('DOMContentLoaded', () => {
  initNavbar();
  initParticles();
  initScrollReveal();
  updateCartBadge();
  updateAuthUI();
  initCounters();
});

// ============ NAVBAR ============
function initNavbar() {
  const navbar = document.getElementById('navbar');
  const hamburger = document.getElementById('hamburger');
  const navLinks = document.getElementById('navLinks');
  const navActions = document.getElementById('navActions');

  if (!navbar) return;

  window.addEventListener('scroll', () => {
    navbar.classList.toggle('scrolled', window.scrollY > 40);
  });

  if (hamburger) {
    hamburger.addEventListener('click', () => {
      navLinks?.classList.toggle('mobile-open');
      navActions?.classList.toggle('mobile-open');
      const spans = hamburger.querySelectorAll('span');
      spans[0].style.transform = navLinks?.classList.contains('mobile-open') ? 'rotate(45deg) translate(5px, 5px)' : '';
      spans[1].style.opacity = navLinks?.classList.contains('mobile-open') ? '0' : '1';
      spans[2].style.transform = navLinks?.classList.contains('mobile-open') ? 'rotate(-45deg) translate(5px, -5px)' : '';
    });
  }

  // Active link
  const currentPage = window.location.pathname.split('/').pop() || 'index.html';
  document.querySelectorAll('.nav-links a').forEach(link => {
    if (link.getAttribute('href') === currentPage) link.classList.add('active');
  });
}

// ============ PARTICLES ============
function initParticles() {
  const container = document.querySelector('.hero-particles');
  if (!container) return;
  for (let i = 0; i < 25; i++) {
    const p = document.createElement('div');
    p.className = 'particle';
    p.style.cssText = `
      left: ${Math.random() * 100}%;
      width: ${Math.random() * 4 + 2}px;
      height: ${Math.random() * 4 + 2}px;
      animation-duration: ${Math.random() * 15 + 10}s;
      animation-delay: ${Math.random() * 10}s;
      opacity: ${Math.random() * 0.5 + 0.2};
    `;
    container.appendChild(p);
  }
}

// ============ SCROLL REVEAL ============
function initScrollReveal() {
  const items = document.querySelectorAll('.reveal');
  if (!items.length) return;
  const observer = new IntersectionObserver((entries) => {
    entries.forEach((entry, i) => {
      if (entry.isIntersecting) {
        setTimeout(() => entry.target.classList.add('visible'), i * 80);
        observer.unobserve(entry.target);
      }
    });
  }, { threshold: 0.1, rootMargin: '0px 0px -50px 0px' });
  items.forEach(el => observer.observe(el));
}

// ============ COUNTER ANIMATION ============
function initCounters() {
  const counters = document.querySelectorAll('[data-count]');
  const observer = new IntersectionObserver((entries) => {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        animateCounter(entry.target);
        observer.unobserve(entry.target);
      }
    });
  });
  counters.forEach(c => observer.observe(c));
}

function animateCounter(el) {
  const target = parseInt(el.dataset.count);
  const suffix = el.dataset.suffix || '';
  const duration = 1800;
  const step = target / (duration / 16);
  let current = 0;
  const timer = setInterval(() => {
    current = Math.min(current + step, target);
    el.textContent = Math.round(current).toLocaleString() + suffix;
    if (current >= target) clearInterval(timer);
  }, 16);
}

// ============ TOAST ============
function showToast(message, type = 'info', duration = 3500) {
  const container = document.getElementById('toastContainer') || createToastContainer();
  const icons = { success: '✅', error: '❌', warning: '⚠️', info: 'ℹ️' };
  const toast = document.createElement('div');
  toast.className = `toast ${type}`;
  toast.innerHTML = `
    <span class="toast-icon">${icons[type] || icons.info}</span>
    <span class="toast-msg">${message}</span>
    <button class="toast-close" onclick="dismissToast(this.parentElement)">✕</button>
  `;
  container.appendChild(toast);
  setTimeout(() => dismissToast(toast), duration);
}

function createToastContainer() {
  const c = document.createElement('div');
  c.id = 'toastContainer';
  c.className = 'toast-container';
  document.body.appendChild(c);
  return c;
}

function dismissToast(toast) {
  if (!toast || !toast.parentElement) return;
  toast.classList.add('hiding');
  setTimeout(() => toast.remove(), 300);
}

// ============ SPINNER ============
function showSpinner() {
  let overlay = document.getElementById('spinnerOverlay');
  if (!overlay) {
    overlay = document.createElement('div');
    overlay.id = 'spinnerOverlay';
    overlay.className = 'spinner-overlay';
    overlay.innerHTML = '<div class="spinner"></div>';
    document.body.appendChild(overlay);
  }
  overlay.classList.add('active');
}

function hideSpinner() {
  document.getElementById('spinnerOverlay')?.classList.remove('active');
}

// ============ CART ============
function saveCart() {
  localStorage.setItem('mv_cart', JSON.stringify(cart));
  updateCartBadge();
}

function updateCartBadge() {
  const badge = document.getElementById('cartBadge');
  const total = cart.reduce((s, i) => s + i.qty, 0);
  if (badge) {
    badge.textContent = total;
    badge.style.display = total > 0 ? 'flex' : 'none';
  }
}

function addToCart(product) {
  const existing = cart.find(i => i.id === product.id);
  if (existing) {
    existing.qty++;
    showToast(`${product.name} qty updated!`, 'success');
  } else {
    cart.push({ ...product, qty: 1 });
    showToast(`${product.name} added to cart! 🛒`, 'success');
  }
  saveCart();
  animateCartIcon();
}

function removeFromCart(id) {
  const item = cart.find(i => i.id === id);
  if (item) showToast(`${item.name} removed from cart`, 'info');
  cart = cart.filter(i => i.id !== id);
  saveCart();
  renderCart();
}

function updateQty(id, delta) {
  const item = cart.find(i => i.id === id);
  if (!item) return;
  item.qty += delta;
  if (item.qty <= 0) { removeFromCart(id); return; }
  saveCart();
  renderCart();
}

function animateCartIcon() {
  const icon = document.getElementById('cartIcon');
  if (!icon) return;
  icon.style.transform = 'scale(1.4)';
  setTimeout(() => icon.style.transform = '', 300);
}

function renderCart() {
  const container = document.getElementById('cartItems');
  const summaryEl = document.getElementById('cartSummary');
  if (!container) return;

  if (cart.length === 0) {
    container.innerHTML = `
      <div class="empty-state">
        <div class="empty-icon">🛒</div>
        <h3 class="empty-title">Your cart is empty</h3>
        <p class="empty-text">Add some products to get started</p>
        <a href="shop.html" class="btn-primary" style="margin-top:1.5rem;display:inline-flex">Browse Products</a>
      </div>`;
    if (summaryEl) summaryEl.innerHTML = '';
    return;
  }

  // ✅ REPLACE WITH THIS:
container.innerHTML = cart.map(item => `
    <div class="cart-item reveal">
      <div class="cart-item-img" style="width:70px;height:70px;border-radius:12px;
           overflow:hidden;background:#f8fafc;border:1px solid #e2e8f0;
           display:flex;align-items:center;justify-content:center;flex-shrink:0;">
        ${item.imageUrl
          ? `<img src="${item.imageUrl}"
                  alt="${(item.name || '').replace(/"/g, '')}"
                  style="width:70px;height:70px;object-fit:cover;"
                  onerror="this.outerHTML='<span style=font-size:30px>${item.emoji || '💊'}</span>'">`
          : `<span style="font-size:30px;">${item.emoji || '💊'}</span>`
        }
      </div>
      <div class="cart-item-info">
        <div class="cart-item-name">${item.name}</div>
        <div class="cart-item-cat">${item.category || 'Medicine'}</div>
        <div class="cart-item-price">₹${(item.price * item.qty).toFixed(2)}</div>
      </div>
      <div class="qty-controls">
        <button class="qty-btn" onclick="updateQty(${item.id}, -1)">−</button>
        <span class="qty-num">${item.qty}</span>
        <button class="qty-btn" onclick="updateQty(${item.id}, 1)">+</button>
      </div>
      <button class="cart-remove" onclick="removeFromCart(${item.id})" title="Remove">🗑️</button>
    </div>
  `).join('');
  const subtotal = cart.reduce((s, i) => s + i.price * i.qty, 0);
  const shipping = subtotal > 500 ? 0 : 50;
  const total = subtotal + shipping;

  if (summaryEl) {
    summaryEl.innerHTML = `
      <div class="summary-row"><span>Subtotal</span><span>₹${subtotal.toFixed(2)}</span></div>
      <div class="summary-row"><span>Shipping</span><span class="${shipping === 0 ? 'free' : ''}">${shipping === 0 ? 'FREE' : '₹' + shipping}</span></div>
      <div class="summary-row"><span>Tax (18% GST)</span><span>₹${(subtotal * 0.18).toFixed(2)}</span></div>
      <div class="summary-row total"><span>Total</span><span>₹${(total + subtotal * 0.18).toFixed(2)}</span></div>
      <button class="btn-full" style="margin-top:1.5rem" onclick="checkout()">
        Proceed to Checkout →
      </button>
      <a href="shop.html" style="display:block;text-align:center;margin-top:1rem;color:var(--c5);font-size:0.85rem;text-decoration:none;">← Continue Shopping</a>
    `;
  }
  initScrollReveal();
}

function checkout() {
  if (!currentUser) {
    showToast('Please login to checkout', 'warning');
    openModal('loginModal');
    return;
  }
  showSpinner();
  setTimeout(() => {
    hideSpinner();
    cart = [];
    saveCart();
    renderCart();
    showToast('🎉 Order placed successfully! Thank you!', 'success', 5000);
  }, 1800);
}

// ============ AUTH UI ============
function updateAuthUI() {
  const authArea = document.getElementById('authArea');
  if (!authArea) return;

  if (currentUser) {
    authArea.innerHTML = `
      <div class="user-dropdown">
        <button class="user-btn">
          <span>👤</span>
          <span>${currentUser.name?.split(' ')[0] || 'User'}</span>
          <span>▾</span>
        </button>
        <div class="dropdown-menu">
          <span class="dropdown-item" style="font-weight:700;color:var(--c1);">👋 ${currentUser.name}</span>
          <hr style="border:none;border-top:1px solid #eee;margin:4px 0;">
          <a href="orders.html" class="dropdown-item">📦 My Orders</a>
          <a href="profile.html" class="dropdown-item">⚙️ Profile</a>
          <button class="dropdown-item danger" onclick="logout()">🚪 Logout</button>
        </div>
      </div>`;
  } else {
    authArea.innerHTML = `
      <button class="btn-nav-auth" onclick="openModal('loginModal')">
        <span>🔐</span> Login
      </button>`;
  }
}

function logout() {
  localStorage.removeItem('mv_user');
  localStorage.removeItem('mv_token');
  currentUser = null;
  updateAuthUI();
  showToast('Logged out successfully', 'info');
}

// ============ MODAL ============
function openModal(id) {
  document.getElementById(id)?.classList.add('open');
  document.body.style.overflow = 'hidden';
}

function closeModal(id) {
  document.getElementById(id)?.classList.remove('open');
  document.body.style.overflow = '';
}

// Close on overlay click
document.addEventListener('click', (e) => {
  if (e.target.classList.contains('modal-overlay')) {
    e.target.classList.remove('open');
    document.body.style.overflow = '';
  }
});

// ============ FORM HELPERS ============
function validateEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

function validatePassword(pw) {
  return pw.length >= 8;
}

function setFieldError(inputId, msg) {
  const input = document.getElementById(inputId);
  const errorEl = document.getElementById(inputId + 'Error');
  input?.classList.add('error');
  input?.classList.remove('success');
  if (errorEl) { errorEl.textContent = msg; errorEl.classList.add('visible'); }
}

function setFieldSuccess(inputId) {
  const input = document.getElementById(inputId);
  const errorEl = document.getElementById(inputId + 'Error');
  input?.classList.remove('error');
  input?.classList.add('success');
  if (errorEl) errorEl.classList.remove('visible');
}

function clearFieldState(inputId) {
  const input = document.getElementById(inputId);
  const errorEl = document.getElementById(inputId + 'Error');
  input?.classList.remove('error', 'success');
  if (errorEl) errorEl.classList.remove('visible');
}

// ============ LOGIN ============
async function handleLogin(e) {
  e?.preventDefault();
  const email = document.getElementById('loginEmail')?.value?.trim();
  const password = document.getElementById('loginPassword')?.value;
  let valid = true;

  clearFieldState('loginEmail'); clearFieldState('loginPassword');

  if (!validateEmail(email)) { setFieldError('loginEmail', 'Enter a valid email address'); valid = false; }
  else setFieldSuccess('loginEmail');

  if (!password) { setFieldError('loginPassword', 'Password is required'); valid = false; }
  else setFieldSuccess('loginPassword');

  if (!valid) return;

  showSpinner();

  try {
    const res = await fetch(`${API_BASE}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password })
    });

    const data = await res.json();

    if (res.ok && data.token) {
      currentUser = { name: data.name, email: data.email };
      localStorage.setItem('mv_user', JSON.stringify(currentUser));
      localStorage.setItem('mv_token', data.token);
      hideSpinner();
      closeModal('loginModal');
      updateAuthUI();
      showToast(`Welcome back, ${data.name}! 👋`, 'success');
    } else {
      hideSpinner();
      setFieldError('loginPassword', data.message || 'Invalid credentials');
      showToast(data.message || 'Login failed', 'error');
    }
  } catch (err) {
    hideSpinner();
    showToast('Server unavailable. Please try again.', 'error');
    console.error(err);
  }
}

// ============ REGISTER - STEP 1: SEND OTP ============
async function handleSendOtp(e) {
  e?.preventDefault();

  const name = document.getElementById('regName')?.value?.trim();
  const email = document.getElementById('regEmail')?.value?.trim();
  const password = document.getElementById('regPassword')?.value;
  let valid = true;

  clearFieldState('regName'); clearFieldState('regEmail'); clearFieldState('regPassword');

  if (!name || name.length < 2) { setFieldError('regName', 'Enter your full name'); valid = false; }
  else setFieldSuccess('regName');

  if (!validateEmail(email)) { setFieldError('regEmail', 'Enter a valid email address'); valid = false; }
  else setFieldSuccess('regEmail');

  if (!validatePassword(password)) { setFieldError('regPassword', 'Password must be at least 8 characters'); valid = false; }
  else setFieldSuccess('regPassword');

  if (!valid) return;

  showSpinner();

  try {
    const res = await fetch(`${API_BASE}/auth/send-otp`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name, email, password })
    });

    const data = await res.json();
    hideSpinner();

    if (res.ok) {
      showToast(`OTP sent to ${email}! Check your inbox 📧`, 'success');
      // Switch to OTP step
      document.getElementById('regStep1').style.display = 'none';
      document.getElementById('regStep2').style.display = 'block';
      document.getElementById('otpEmail').textContent = email;
      startOtpTimer();
    } else {
      showToast(data.message || 'Failed to send OTP', 'error');
    }
  } catch (err) {
    hideSpinner();
    showToast('Server unavailable. Please try again.', 'error');
  }
}

// ============ REGISTER - STEP 2: VERIFY OTP ============
async function handleVerifyOtp(e) {
  e?.preventDefault();

  const inputs = document.querySelectorAll('.otp-input');
  const otp = Array.from(inputs).map(i => i.value).join('');

  if (otp.length < 6) {
    showToast('Please enter the complete 6-digit OTP', 'warning');
    return;
  }

  const email = document.getElementById('regEmail')?.value?.trim();
  showSpinner();

  try {
    const res = await fetch(`${API_BASE}/auth/verify-otp`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, otp })
    });

    const data = await res.json();
    hideSpinner();

    if (res.ok && data.token) {
      currentUser = { name: data.name, email: data.email };
      localStorage.setItem('mv_user', JSON.stringify(currentUser));
      localStorage.setItem('mv_token', data.token);
      if (otpTimer) clearInterval(otpTimer);
      closeModal('registerModal');
      updateAuthUI();
      showToast(`Welcome to MediVault, ${data.name}! 🎉`, 'success', 5000);
    } else {
      showToast(data.message || 'Invalid or expired OTP', 'error');
    }
  } catch (err) {
    hideSpinner();
    showToast('Server unavailable. Please try again.', 'error');
  }
}

// OTP Input Auto-Focus
document.addEventListener('input', (e) => {
  if (!e.target.classList.contains('otp-input')) return;
  const inputs = document.querySelectorAll('.otp-input');
  const idx = Array.from(inputs).indexOf(e.target);
  if (e.target.value && idx < inputs.length - 1) inputs[idx + 1].focus();
});

document.addEventListener('keydown', (e) => {
  if (!e.target.classList.contains('otp-input')) return;
  if (e.key === 'Backspace' && !e.target.value) {
    const inputs = document.querySelectorAll('.otp-input');
    const idx = Array.from(inputs).indexOf(e.target);
    if (idx > 0) inputs[idx - 1].focus();
  }
});

// OTP Timer
function startOtpTimer(seconds = 120) {
  let remaining = seconds;
  const timerEl = document.getElementById('otpCountdown');
  if (otpTimer) clearInterval(otpTimer);

  otpTimer = setInterval(() => {
    remaining--;
    const mins = Math.floor(remaining / 60).toString().padStart(2, '0');
    const secs = (remaining % 60).toString().padStart(2, '0');
    if (timerEl) timerEl.textContent = `${mins}:${secs}`;

    if (remaining <= 0) {
      clearInterval(otpTimer);
      if (timerEl) timerEl.textContent = 'Expired';
      showToast('OTP expired. Please request a new one.', 'warning');
    }
  }, 1000);
}

async function resendOtp() {
  const email = document.getElementById('regEmail')?.value?.trim();
  if (!email) return;
  showSpinner();
  try {
    await fetch(`${API_BASE}/auth/resend-otp`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email })
    });
    hideSpinner();
    showToast('New OTP sent!', 'success');
    startOtpTimer();
  } catch {
    hideSpinner();
    showToast('Failed to resend OTP', 'error');
  }
}

// ============ FORGOT PASSWORD ============
async function handleForgotPassword(e) {
  e?.preventDefault();
  const email = document.getElementById('fpEmail')?.value?.trim();
  if (!validateEmail(email)) {
    setFieldError('fpEmail', 'Enter a valid email');
    return;
  }
  showSpinner();
  try {
    const res = await fetch(`${API_BASE}/auth/forgot-password`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email })
    });
    hideSpinner();
    if (res.ok) {
      showToast('Password reset OTP sent to your email!', 'success');
      document.getElementById('fpStep1').style.display = 'none';
      document.getElementById('fpStep2').style.display = 'block';
    } else {
      showToast('Email not found', 'error');
    }
  } catch {
    hideSpinner();
    showToast('Server error', 'error');
  }
}

// ============ TOGGLE PASSWORD VISIBILITY ============
function togglePassword(id) {
  const input = document.getElementById(id);
  const btn = input?.nextElementSibling;
  if (!input) return;
  if (input.type === 'password') {
    input.type = 'text';
    if (btn) btn.textContent = '🙈';
  } else {
    input.type = 'password';
    if (btn) btn.textContent = '👁';
  }
}

// ============ PRODUCT SEARCH & FILTER ============
function filterProducts() {
  const query = document.getElementById('searchInput')?.value?.toLowerCase() || '';
  const category = document.getElementById('categoryFilter')?.value?.toLowerCase() || '';
  const cards = document.querySelectorAll('.product-card[data-name]');

  let visible = 0;
  cards.forEach(card => {
    const name = card.dataset.name?.toLowerCase() || '';
    const cat = card.dataset.category?.toLowerCase() || '';
    const matchQ = !query || name.includes(query);
    const matchC = !category || cat === category;
    card.style.display = (matchQ && matchC) ? 'block' : 'none';
    if (matchQ && matchC) visible++;
  });

  const noResults = document.getElementById('noResults');
  if (noResults) noResults.style.display = visible === 0 ? 'block' : 'none';
}

// ============ GET TOKEN ============
function getToken() {
  return localStorage.getItem('mv_token');
}

// ============ API HELPER ============
async function apiFetch(url, options = {}) {
  const token = getToken();
  const headers = {
    'Content-Type': 'application/json',
    ...(token ? { 'Authorization': `Bearer ${token}` } : {}),
    ...options.headers
  };
  const response = await fetch(`${API_BASE}${url}`, { ...options, headers });
  if (response.status === 401) {
    logout();
    showToast('Session expired. Please login again.', 'warning');
    throw new Error('Unauthorized');
  }
  return response;
}

// ============ RESET PASSWORD — STEP 2 ============
async function handleResetPassword() {
  const otpBoxes    = document.querySelectorAll('.fp-otp');
  const otp         = Array.from(otpBoxes).map(b => b.value.trim()).join('');
  const newPassword = document.getElementById('fpNewPassword')?.value?.trim();
  const email       = document.getElementById('fpEmail')?.value?.trim();

  if (otp.length < 6) {
    showToast('Enter all 6 OTP digits', 'error');
    return;
  }
  if (!newPassword || newPassword.length < 8) {
    showToast('Password must be at least 8 characters', 'error');
    return;
  }
  if (!email) {
    showToast('Session expired. Please start again.', 'error');
    document.getElementById('fpStep2').style.display = 'none';
    document.getElementById('fpStep1').style.display = 'block';
    return;
  }

  showSpinner();
  try {
    const res = await fetch(`${API_BASE}/auth/reset-password`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, otp, newPassword })
    });
    hideSpinner();
    if (res.ok) {
      showToast('Password reset successfully! Please login.', 'success');
      otpBoxes.forEach(b => b.value = '');
      document.getElementById('fpNewPassword').value = '';
      setTimeout(() => { closeModal('forgotModal'); openModal('loginModal'); }, 1500);
    } else {
      const data = await res.json().catch(() => ({}));
      showToast(data.message || 'Invalid or expired OTP', 'error');
    }
  } catch {
    hideSpinner();
    showToast('Cannot connect to server', 'error');
  }
}
