/* =========================================================
   Barber & Brew — Frontend Application Script
   ========================================================= */

const API = {
    catalog: 'public/api/catalog.php',
    barbers: 'public/api/barbers.php',
    login: 'public/auth/login.php',
    register: 'public/auth/register.php',
    logout: 'public/auth/logout.php',
    createOrder: 'public/api/create_order.php',
    myOrders: 'public/api/my_orders.php',
    barberBookings: 'public/api/barber_bookings.php',
    barberUpdate: 'public/api/barber_update_booking.php',
    confirmPayment: 'public/api/admin_confirm_payment.php',
    adminOrders: 'public/api/admin_orders.php',
    completeOrder: 'public/api/admin_complete_order.php',
    cancelOrder: 'public/api/cancel_order.php'
};

let csrfToken = '';

const STATUS_ID = {
    awaiting_payment: 'Menunggu pembayaran',
    paid: 'Dibayar',
    processing: 'Diproses',
    completed: 'Selesai',
    cancelled: 'Dibatalkan',
    pending: 'Menunggu',
    failed: 'Gagal',
    refunded: 'Dikembalikan',
    confirmed: 'Terkonfirmasi',
    in_progress: 'Dikerjakan'
};

const statusId = (v) => STATUS_ID[v] || v || '-';

const rupiah = (n) =>
    new Intl.NumberFormat('id-ID', {
        style: 'currency',
        currency: 'IDR',
        maximumFractionDigits: 0
    }).format(Number(n || 0));

const escapeHtml = (s) =>
    String(s ?? '').replace(/[&<>"']/g, (c) => ({
        '&': '&amp;',
        '<': '&lt;',
        '>': '&gt;',
        '"': '&quot;',
        "'": '&#39;'
    }[c]));

/* =========================================================
   Core Helpers & Authentication
   ========================================================= */

async function api(url, options = {}) {
    const headers = {
        'Accept': 'application/json',
        ...(options.body ? { 'Content-Type': 'application/json' } : {}),
        ...(options.method === 'POST' ? { 'X-CSRF-Token': csrfToken } : {}),
        ...(options.headers || {})
    };

    const res = await fetch(url, {
        credentials: 'same-origin',
        ...options,
        headers
    });

    let data;
    try {
        data = await res.json();
    } catch {
        throw new Error('Server tidak mengirim respons JSON yang valid.');
    }

    if (res.status === 401 && !url.includes('auth/login')) {
        if (!location.pathname.endsWith('login.html')) {
            location.href = 'login.html?sesi=habis';
        }
        throw new Error('Sesi berakhir. Silakan masuk kembali.');
    }

    if (!res.ok || data.ok === false) {
        throw new Error(data.message || `Permintaan gagal (${res.status})`);
    }

    return data;
}

async function requireAuth(role) {
    const d = await api('public/auth/me.php');
    csrfToken = d.csrf_token;

    if (d.user.role !== role) {
        redirectByRole(d.user.role);
        throw new Error('Halaman ini bukan untuk role Anda.');
    }

    return d.user;
}

async function getCsrf() {
    const d = await api('public/api/csrf_token.php');
    csrfToken = d.csrf_token;
    return csrfToken;
}

function showMessage(el, msg, type = '') {
    if (!el) return;
    el.textContent = msg;
    el.className = 'notice' + (type ? ' ' + type : '');
    el.hidden = false;
}

function hideMessage(el) {
    if (el) el.hidden = true;
}

function redirectByRole(role) {
    location.href =
        role === 'barber'
            ? 'barber.html'
            : role === 'admin'
                ? 'admin.html'
                : 'customer.html';
}

/* =========================================================
   1. Login & Register Page (login.html)
   ========================================================= */

async function initAuth() {
    const form = document.querySelector('#auth-form');
    if (!form) return;

    const mode = document.querySelector('#auth-mode');
    const msg = document.querySelector('#auth-message');
    const submit = document.querySelector('#auth-submit');
    const switchLink = document.querySelector('#switch-mode');
    const password = document.querySelector('#password');

    function setMode(register) {
        mode.value = register ? 'register' : 'login';

        document.querySelectorAll('[data-register-only]').forEach((x) => {
            x.hidden = !register;
            const input = x.querySelector('input');
            if (input) input.required = register;
        });

        document.querySelectorAll('[data-login-only]').forEach((x) => {
            x.hidden = register;
        });

        document.querySelector('#auth-title').textContent = register
            ? 'Buat Akun'
            : 'Selamat Datang';

        document.querySelector('#auth-subtitle').textContent = register
            ? 'Daftar sebagai pelanggan Barber & Brew.'
            : 'Masuk untuk melanjutkan pesanan dan reservasi.';

        document.querySelector('#switch-copy').textContent = register
            ? 'Sudah punya akun?'
            : 'Belum punya akun?';

        switchLink.textContent = register ? 'Masuk sekarang' : 'Daftar sekarang';
        submit.textContent = register ? 'Daftar' : 'Masuk';
        password.autocomplete = register ? 'new-password' : 'current-password';
        password.placeholder = register ? 'Minimal 8 karakter' : 'Masukkan password';
        hideMessage(msg);
    }

    switchLink?.addEventListener('click', (e) => {
        e.preventDefault();
        setMode(mode.value !== 'register');
    });

    const qs = new URLSearchParams(location.search);
    if (qs.get('daftar') === '1') setMode(true);
    if (qs.get('sesi') === 'habis') {
        showMessage(msg, 'Sesi Anda berakhir atau belum masuk. Silakan login terlebih dahulu.', 'error');
    }

    try {
        await getCsrf();
    } catch (err) {
        showMessage(msg, `Tidak dapat menghubungi server keamanan: ${err.message}`, 'error');
    }

    form.addEventListener('submit', async (e) => {
        e.preventDefault();
        hideMessage(msg);
        submit.disabled = true;

        try {
            if (!csrfToken) await getCsrf();

            const fd = new FormData(form);
            const payload = {
                email: String(fd.get('email') || '').trim(),
                password: String(fd.get('password') || '')
            };

            const registering = mode.value === 'register';
            const endpoint = registering ? API.register : API.login;

            if (registering) {
                payload.name = String(fd.get('name') || '').trim();
                payload.phone = String(fd.get('phone') || '').trim();
            } else {
                payload.remember = fd.get('remember') !== null;
            }

            const data = await api(endpoint, {
                method: 'POST',
                body: JSON.stringify(payload)
            });

            if (registering) {
                showMessage(msg, data.message || 'Registrasi berhasil. Silakan login.', 'success');
                form.reset();
                setMode(false);
                return;
            }

            csrfToken = data.csrf_token;
            showMessage(msg, data.message, 'success');
            redirectByRole(data.user.role);
        } catch (err) {
            showMessage(msg, err.message, 'error');
        } finally {
            submit.disabled = false;
        }
    });
}

/* =========================================================
   2. Landing Page (index.html)
   ========================================================= */

async function initHome() {
    const root = document.querySelector('#home-services');
    const menu = document.querySelector('#home-menu');
    if (!root && !menu) return;

    try {
        const d = await api(API.catalog);

        if (root) {
            root.innerHTML = d.services.length
                ? d.services.map((s) => `
                    <article class="panel p-6 flex flex-col">
                        <div class="text-3xl mb-4">✂️</div>
                        <h3 class="display text-xl font-bold">${escapeHtml(s.name)}</h3>
                        <p class="text-stone-500 text-sm my-3 flex-1">
                            ${escapeHtml(s.description || 'Layanan barber profesional.')}
                        </p>
                        <div class="flex justify-between items-center">
                            <b class="brand price">${rupiah(s.price)}</b>
                            <span class="text-xs text-stone-500">${s.duration_minutes} menit</span>
                        </div>
                        <a href="login.html" class="btn btn-dark mt-4 text-center text-sm">
                            Reservasi
                        </a>
                    </article>
                `).join('')
                : '<p class="text-stone-500">Belum ada layanan tersedia.</p>';
        }

        if (menu) {
            menu.innerHTML = d.cafe_products.length
                ? d.cafe_products.map((p) => `
                    <article class="panel p-5 menu-card flex flex-col justify-between" data-category="${escapeHtml(p.category || 'Café')}">
                        <div class="flex justify-between gap-3">
                            <div>
                                <b class="block text-stone-900">${escapeHtml(p.name)}</b>
                                <p class="text-sm text-stone-500 mt-1">${escapeHtml(p.description || '')}</p>
                            </div>
                            <b class="brand price whitespace-nowrap">${rupiah(p.price)}</b>
                        </div>
                        <p class="text-xs text-stone-400 mt-4 pt-3 border-t border-stone-100">
                            ${escapeHtml(p.category || 'Café')} · ${Number(p.stock) > 0 ? 'Tersedia' : 'Stok habis'}
                        </p>
                    </article>
                `).join('')
                : '<p class="text-stone-500">Belum ada menu tersedia.</p>';

            renderMenuTabs('#home-menu-tabs', '#home-menu .menu-card');
        }
    } catch (e) {
        const msg = `<p class="notice error">${escapeHtml(e.message)}</p>`;
        if (root) root.innerHTML = msg;
        if (menu) menu.innerHTML = msg;
    }
}

function renderMenuTabs(boxSel = '#product-tabs', cardSel = '#products .product-card') {
    const box = document.querySelector(boxSel);
    if (!box) return;

    const cards = [...document.querySelectorAll(cardSel)];
    const cats = [...new Set(cards.map((c) => c.dataset.category))];

    if (cats.length < 2) {
        box.innerHTML = '';
        return;
    }

    const baseTabClass =
        'menu-tab rounded-full border px-4 py-1.5 text-xs font-semibold transition-all cursor-pointer';
    const activeTabClass = 'active bg-stone-950 text-amber-400 border-stone-950 shadow-xs';
    const inactiveTabClass = 'bg-white text-stone-700 border-stone-200 hover:border-amber-400';

    box.innerHTML = ['Semua', ...cats]
        .map((c, i) => `
            <button type="button"
                class="${baseTabClass} ${i === 0 ? activeTabClass : inactiveTabClass}"
                data-cat="${i === 0 ? '' : escapeHtml(c)}">
                ${escapeHtml(c)}
            </button>
        `)
        .join('');

    box.querySelectorAll('.menu-tab').forEach((btn) => {
        btn.addEventListener('click', () => {
            box.querySelectorAll('.menu-tab').forEach((x) => {
                const isActive = x === btn;
                x.className = `${baseTabClass} ${isActive ? activeTabClass : inactiveTabClass}`;
            });

            cards.forEach((c) => {
                c.style.display =
                    btn.dataset.cat && c.dataset.category !== btn.dataset.cat ? 'none' : '';
            });
        });
    });
}

/* =========================================================
   3. Customer Workspace (customer.html)
   ========================================================= */

function updateSummary(catalog) {
    const box = document.querySelector('#order-summary');
    if (!box) return;

    const svc = catalog.services.find(
        (s) => String(s.id) === document.querySelector('#service-id').value
    );
    const bar = catalog.barbers.find(
        (x) => String(x.id) === document.querySelector('#barber-id').value
    );
    const date = document.querySelector('#booking-date').value;
    const time = document.querySelector('#booking-time').value;

    let total = 0;
    const rows = [];

    if (svc) {
        total += Number(svc.price);
        rows.push(`
            <div class="sum-row flex justify-between items-center text-sm">
                <span>${escapeHtml(svc.name)} <small class="text-stone-400">(${svc.duration_minutes} menit)</small></span>
                <b>${rupiah(svc.price)}</b>
            </div>
        `);
        rows.push(`
            <p class="sum-note text-xs text-stone-500">
                ${bar ? 'Barber: ' + escapeHtml(bar.name) : 'Barber belum dipilih'} ·
                ${date && time ? `${escapeHtml(date)} pukul ${escapeHtml(time)}` : 'jadwal belum lengkap'}
            </p>
        `);
    }

    document.querySelectorAll('input[name="product"]:checked').forEach((x) => {
        const qtyInput = document.querySelector(`[data-qty="${x.value}"]`);
        const qty = Math.max(1, Math.min(50, Number(qtyInput?.value) || 1));
        const line = Number(x.dataset.price) * qty;
        total += line;
        const name = x.closest('label').querySelector('b').textContent;

        rows.push(`
            <div class="sum-row flex justify-between items-center text-sm">
                <span>${escapeHtml(name)} × ${qty}</span>
                <b>${rupiah(line)}</b>
            </div>
        `);
    });

    box.innerHTML = rows.length
        ? rows.join('') +
          `<div class="sum-total flex justify-between items-center border-t border-stone-200 pt-3 mt-3 font-bold text-base">
              <span>Total</span>
              <b class="brand">${rupiah(total)}</b>
           </div>`
        : '<p class="sum-note text-sm text-stone-500">Belum ada pilihan. Pilih layanan barber atau menu café.</p>';
}

async function initCustomer() {
    const form = document.querySelector('#booking-form');
    if (!form) return;

    const msg = document.querySelector('#customer-message');
    let catalog = { services: [], barbers: [] };

    try {
        await requireAuth('customer');
        const [cat, b] = await Promise.all([api(API.catalog), api(API.barbers)]);

        document.querySelector('#service-id').innerHTML =
            '<option value="">Pilih layanan (opsional jika hanya pesan café)</option>' +
            cat.services
                .map(
                    (x) =>
                        `<option value="${x.id}">${escapeHtml(x.name)} — ${rupiah(x.price)} (${x.duration_minutes} menit)</option>`
                )
                .join('');

        document.querySelector('#barber-id').innerHTML =
            '<option value="">Pilih barber</option>' +
            b.barbers
                .map(
                    (x) =>
                        `<option value="${x.id}">${escapeHtml(x.name)}${
                            x.experience_years ? ` — ${x.experience_years} th pengalaman` : ''
                        }</option>`
                )
                .join('');

        document.querySelector('#products').innerHTML = cat.cafe_products.length
            ? cat.cafe_products
                  .map(
                      (p) => `
                        <label class="product-card flex items-center gap-3 rounded-xl border border-stone-200 bg-stone-50/70 p-3.5 hover:border-amber-400 transition-colors cursor-pointer"
                            data-category="${escapeHtml(p.category || 'Café')}">
                            <input type="checkbox" name="product" value="${p.id}" data-price="${p.price}"
                                class="h-4 w-4 rounded border-stone-300 text-amber-500 focus:ring-amber-500">
                            <span class="flex-1 min-w-0">
                                <b class="block text-sm text-stone-900 truncate">${escapeHtml(p.name)}</b>
                                <small class="text-xs text-stone-500">${escapeHtml(p.category || 'Café')} · Stok ${p.stock}</small>
                                <b class="brand text-sm block mt-0.5">${rupiah(p.price)}</b>
                            </span>
                            <input class="field w-16 text-center" type="number" min="1" max="50" value="1"
                                aria-label="Jumlah ${escapeHtml(p.name)}" data-qty="${p.id}">
                        </label>
                    `
                  )
                  .join('')
            : '<p class="text-stone-500 text-sm">Belum ada produk tersedia.</p>';

        document.querySelector('#booking-date').min = new Date().toLocaleDateString('en-CA');
        catalog = { services: cat.services, barbers: b.barbers };

        renderMenuTabs();
        updateSummary(catalog);
    } catch (e) {
        showMessage(msg, e.message, 'error');
    }

    ['input', 'change'].forEach((ev) =>
        form.addEventListener(ev, () => updateSummary(catalog))
    );

    form.addEventListener('reset', () => setTimeout(() => updateSummary(catalog), 0));

    form.addEventListener('submit', async (e) => {
        e.preventDefault();
        hideMessage(msg);

        const service = document.querySelector('#service-id').value;
        const barber = document.querySelector('#barber-id').value;
        const items = [...document.querySelectorAll('input[name="product"]:checked')].map((x) => ({
            product_id: Number(x.value),
            quantity: Number(document.querySelector(`[data-qty="${x.value}"]`).value)
        }));

        const payload = { items };

        if (service) {
            payload.service_id = Number(service);
            payload.barber_id = Number(barber);
            payload.booking_date = document.querySelector('#booking-date').value;
            payload.start_time = document.querySelector('#booking-time').value;
            payload.note = document.querySelector('#booking-note').value;
        }

        try {
            const d = await api(API.createOrder, {
                method: 'POST',
                body: JSON.stringify(payload)
            });

            showMessage(
                msg,
                `${d.message} Kode pesanan: ${d.order.code}. Total: ${rupiah(d.order.total)}. Silakan menunggu konfirmasi pembayaran admin.`,
                'success'
            );

            form.reset();
            await loadMyOrders();
        } catch (err) {
            showMessage(msg, err.message, 'error');
        }
    });

    await loadMyOrders();
}

async function loadMyOrders() {
    const target = document.querySelector('#orders-list');
    if (!target) return;

    try {
        const d = await api(API.myOrders);

        if (!d.orders.length) {
            target.innerHTML = '<p class="text-stone-500 text-sm">Belum ada pesanan.</p>';
            return;
        }

        target.innerHTML = d.orders
            .map((o) => {
                const canCancel =
                    o.status === 'awaiting_payment' && o.payment_status === 'pending';

                return `
                    <article class="panel p-5">
                        <div class="flex flex-wrap justify-between gap-2">
                            <b class="font-mono text-sm text-stone-900">${escapeHtml(o.order_code)}</b>
                            <span class="text-xs text-stone-500">
                                ${escapeHtml(statusId(o.status))} · Pembayaran: ${escapeHtml(statusId(o.payment_status))}
                            </span>
                        </div>

                        <p class="font-bold brand mt-2">${rupiah(o.total)}</p>

                        ${
                            o.booking
                                ? `<p class="text-xs text-stone-600 mt-2">
                                    Reservasi: ${escapeHtml(o.booking.date)} pukul ${escapeHtml(o.booking.start_time)} ·
                                    ${escapeHtml(o.booking.barber_name)} · ${escapeHtml(statusId(o.booking.status))}
                                   </p>`
                                : ''
                        }

                        <ul class="text-xs text-stone-600 mt-2 space-y-1">
                            ${o.items
                                .map(
                                    (i) =>
                                        `<li>${escapeHtml(i.name)} × ${i.quantity} — ${rupiah(i.line_total)}</li>`
                                )
                                .join('')}
                        </ul>

                        ${
                            canCancel
                                ? `<button type="button"
                                    class="btn btn-danger mt-3 w-full rounded-xl border border-red-200 bg-red-50 px-3 py-2 text-xs font-semibold text-red-700 hover:bg-red-600 hover:text-white transition-colors"
                                    data-cancel="${o.id}"
                                    data-code="${escapeHtml(o.order_code)}">
                                    Batalkan pesanan
                                   </button>`
                                : ''
                        }
                    </article>
                `;
            })
            .join('');

        target.querySelectorAll('[data-cancel]').forEach((btn) =>
            btn.addEventListener('click', () =>
                cancelOrder(btn, document.querySelector('#customer-message'), loadMyOrders)
            )
        );
    } catch (e) {
        target.innerHTML = `<p class="notice error">${escapeHtml(e.message)}</p>`;
    }
}

async function cancelOrder(btn, msg, reload) {
    if (
        !window.confirm(
            `Batalkan pesanan ${btn.dataset.code}? Reservasi dan stok café akan dikembalikan.`
        )
    ) {
        return;
    }

    btn.disabled = true;

    try {
        const d = await api(API.cancelOrder, {
            method: 'POST',
            body: JSON.stringify({ order_id: Number(btn.dataset.cancel) })
        });
        showMessage(msg, `${d.message} (${btn.dataset.code})`, 'success');
        await reload();
    } catch (err) {
        showMessage(msg, err.message, 'error');
        btn.disabled = false;
    }
}

/* =========================================================
   4. Barber Dashboard (barber.html)
   ========================================================= */

async function initBarber() {
    const target = document.querySelector('#barber-bookings');
    if (!target) return;

    const msg = document.querySelector('#barber-message');

    try {
        await requireAuth('barber');
        const d = await api(API.barberBookings);
        csrfToken = d.csrf_token;

        if (!d.bookings.length) {
            target.innerHTML =
                '<div class="panel p-8 text-center text-stone-500 text-sm">Belum ada reservasi.</div>';
            return;
        }

        target.innerHTML = d.bookings
            .map(
                (b) => `
                    <article class="panel p-5">
                        <div class="flex flex-wrap justify-between gap-2">
                            <b class="text-stone-900">${escapeHtml(b.customer_name)} · ${escapeHtml(b.service_name)}</b>
                            <span class="badge">${escapeHtml(statusId(b.booking_status))}</span>
                        </div>

                        <p class="text-sm text-stone-500 mt-2">
                            ${escapeHtml(b.booking_date)} · ${escapeHtml(b.start_time)}–${escapeHtml(b.end_time)} ·
                            <b class="brand">${rupiah(b.service_price_snapshot)}</b>
                        </p>

                        <p class="text-xs text-stone-600 mt-1.5">
                            Pembayaran: <b>${escapeHtml(statusId(b.payment_status))}</b> ·
                            Pesanan: <b>${escapeHtml(statusId(b.order_status))}</b>
                        </p>

                        <p class="text-sm text-stone-700 mt-2 rounded-lg bg-stone-50 border border-stone-200/80 px-3 py-2">
                            Catatan: ${escapeHtml(b.customer_note || '-')}
                        </p>

                        ${
                            b.booking_status === 'confirmed'
                                ? `<button class="btn btn-dark mt-3" data-update="${b.id}" data-status="in_progress">
                                    Mulai pengerjaan
                                   </button>`
                                : b.booking_status === 'in_progress'
                                    ? `<button class="btn btn-gold mt-3" data-update="${b.id}" data-status="completed">
                                        Tandai selesai
                                       </button>`
                                    : ''
                        }
                    </article>
                `
            )
            .join('');

        target.querySelectorAll('[data-update]').forEach((btn) =>
            btn.addEventListener('click', async () => {
                btn.disabled = true;
                try {
                    await api(API.barberUpdate, {
                        method: 'POST',
                        body: JSON.stringify({
                            booking_id: Number(btn.dataset.update),
                            status: btn.dataset.status
                        })
                    });
                    showMessage(msg, 'Status reservasi berhasil diperbarui.', 'success');
                    await initBarber();
                } catch (e) {
                    showMessage(msg, e.message, 'error');
                    btn.disabled = false;
                }
            })
        );
    } catch (e) {
        target.innerHTML = `<p class="notice error">${escapeHtml(e.message)}</p>`;
    }
}

/* =========================================================
   5. Admin Cashier Dashboard (admin.html)
   ========================================================= */

async function initAdmin() {
    const list = document.querySelector('#admin-orders');
    if (!list) return;

    const msg = document.querySelector('#admin-message');
    const form = document.querySelector('#payment-form');
    const search = document.querySelector('#order-search');
    const filter = document.querySelector('#order-filter');
    let orders = [];

    try {
        await requireAuth('admin');
    } catch (e) {
        showMessage(msg, e.message, 'error');
        return;
    }

    function card(o) {
        const pending = o.payment_status === 'pending' && o.status === 'awaiting_payment';
        const ready = o.status === 'paid' && o.payment_status === 'paid' && !o.booking_id;

        const booking = o.booking_date
            ? `<p class="text-sm text-stone-700 mt-2">
                Reservasi: ${escapeHtml(o.booking_date)} pukul ${escapeHtml(String(o.start_time).slice(0, 5))}–${escapeHtml(String(o.end_time).slice(0, 5))} ·
                ${escapeHtml(o.barber_name || '-')}
               </p>`
            : '';

        const items = o.items
            .map(
                (i) =>
                    `<li>${escapeHtml(i.name)} × ${i.quantity} — ${rupiah(i.line_total)}</li>`
            )
            .join('');

        const actions =
            pending || ready
                ? `<div class="flex flex-wrap gap-2 mt-4 pt-3 border-t border-stone-100">
                    ${
                        pending
                            ? `<button class="btn btn-dark" data-confirm="${o.id}" data-code="${escapeHtml(o.order_code)}">
                                Konfirmasi pembayaran QRIS
                               </button>
                               <button class="btn btn-danger rounded-xl border border-red-200 bg-red-50 px-4 py-2 text-xs font-semibold text-red-700 hover:bg-red-600 hover:text-white transition-colors"
                                data-cancel="${o.id}" data-code="${escapeHtml(o.order_code)}">
                                Batalkan
                               </button>`
                            : ''
                    }
                    ${
                        ready
                            ? `<button class="btn btn-gold" data-complete="${o.id}" data-code="${escapeHtml(o.order_code)}">
                                Tandai selesai
                               </button>`
                            : ''
                    }
                   </div>`
                : '';

        return `
            <article class="panel p-5">
                <div class="flex flex-wrap justify-between gap-2">
                    <b class="font-mono text-stone-900">
                        ${escapeHtml(o.order_code)}
                        <span class="text-stone-400 font-sans font-normal text-xs">(ID ${o.id})</span>
                    </b>
                    <span class="text-xs text-stone-500">
                        ${escapeHtml(statusId(o.status))} · Pembayaran: ${escapeHtml(statusId(o.payment_status))}
                    </span>
                </div>

                <p class="text-sm text-stone-600 mt-1">
                    ${escapeHtml(o.customer_name)} · ${escapeHtml(o.customer_phone || '-')} · ${escapeHtml(o.created_at || '')}
                </p>

                <p class="font-bold brand mt-2">${rupiah(o.total)}</p>
                ${booking}
                <ul class="text-sm text-stone-600 mt-2 space-y-1">${items}</ul>
                ${actions}
            </article>
        `;
    }

    function render() {
        const q = search.value.trim().toLowerCase();
        const fv = filter.value;
        const isReady = (o) => o.status === 'paid' && o.payment_status === 'paid' && !o.booking_id;

        const rows = orders.filter(
            (o) =>
                (fv === 'all' ||
                    (fv === 'pending' && o.payment_status === 'pending') ||
                    (fv === 'ready' && isReady(o))) &&
                (!q ||
                    o.order_code.toLowerCase().includes(q) ||
                    String(o.id) === q ||
                    (o.customer_name || '').toLowerCase().includes(q))
        );

        list.innerHTML = rows.length
            ? rows.map(card).join('')
            : '<p class="text-stone-500 text-sm text-center py-6">Tidak ada pesanan yang cocok.</p>';

        list.querySelectorAll('[data-cancel]').forEach((btn) =>
            btn.addEventListener('click', () => cancelOrder(btn, msg, load))
        );

        list.querySelectorAll('[data-complete]').forEach((btn) =>
            btn.addEventListener('click', async () => {
                if (
                    !window.confirm(
                        `Tandai pesanan ${btn.dataset.code} sebagai selesai (sudah diantar/diambil)?`
                    )
                ) {
                    return;
                }

                btn.disabled = true;
                try {
                    const d = await api(API.completeOrder, {
                        method: 'POST',
                        body: JSON.stringify({ order_id: Number(btn.dataset.complete) })
                    });
                    showMessage(msg, `${d.message} (${btn.dataset.code})`, 'success');
                    await load();
                } catch (err) {
                    showMessage(msg, err.message, 'error');
                    btn.disabled = false;
                }
            })
        );

        list.querySelectorAll('[data-confirm]').forEach((btn) =>
            btn.addEventListener('click', async () => {
                if (
                    !window.confirm(
                        `Konfirmasi pembayaran QRIS untuk pesanan ${btn.dataset.code}?`
                    )
                ) {
                    return;
                }

                btn.disabled = true;
                try {
                    const d = await api(API.confirmPayment, {
                        method: 'POST',
                        body: JSON.stringify({ order_id: Number(btn.dataset.confirm) })
                    });
                    showMessage(msg, `${d.message} (${btn.dataset.code})`, 'success');
                    await load();
                } catch (err) {
                    showMessage(msg, err.message, 'error');
                    btn.disabled = false;
                }
            })
        );
    }

    async function load() {
        try {
            const d = await api(API.adminOrders);
            orders = d.orders;
            render();
        } catch (err) {
            list.innerHTML = `<p class="notice error">${escapeHtml(err.message)}</p>`;
        }
    }

    search.addEventListener('input', render);
    filter.addEventListener('change', render);

    form.addEventListener('submit', async (e) => {
        e.preventDefault();
        const ref = String(new FormData(form).get('order_ref') || '').trim();
        const payload = /^\d+$/.test(ref)
            ? { order_id: Number(ref) }
            : { order_code: ref.toUpperCase() };

        try {
            const d = await api(API.confirmPayment, {
                method: 'POST',
                body: JSON.stringify(payload)
            });
            showMessage(msg, d.message, 'success');
            form.reset();
            await load();
        } catch (err) {
            showMessage(msg, err.message, 'error');
        }
    });

    await load();
}

/* =========================================================
   6. Logout & Initialization
   ========================================================= */

async function logout() {
    try {
        await api(API.logout, {
            method: 'POST',
            body: JSON.stringify({})
        });
        location.href = 'login.html';
    } catch (e) {
        alert(e.message);
    }
}

document.addEventListener('DOMContentLoaded', () => {
    initAuth();
    initHome();
    initCustomer();
    initBarber();
    initAdmin();
    document
        .querySelectorAll('[data-logout]')
        .forEach((x) => x.addEventListener('click', logout));
});