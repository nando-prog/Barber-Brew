<?php

declare(strict_types=1);

require_once __DIR__ . '/../../app/bootstrap.php';

// Membatalkan pesanan yang BELUM dibayar.
// Customer hanya boleh membatalkan pesanannya sendiri; admin boleh semua.
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(405, [
        'ok' => false,
        'message' => 'Method tidak diizinkan.'
    ]);
}

$user = requireRole(['customer', 'admin']);

verifyCsrf();

$data = requestData();
$orderId = filter_var(
    $data['order_id'] ?? null,
    FILTER_VALIDATE_INT
);
$orderCode = strtoupper(trim((string) ($data['order_code'] ?? '')));

$byCode = $orderCode !== '';

if ($byCode) {
    if (!preg_match('/^[A-Z0-9]{4,32}$/', $orderCode)) {
        jsonResponse(422, [
            'ok' => false,
            'message' => 'Kode pesanan tidak valid.'
        ]);
    }
} elseif ($orderId === false || $orderId < 1) {
    jsonResponse(422, [
        'ok' => false,
        'message' => 'ID atau kode pesanan tidak valid.'
    ]);
}

try {
    $pdo->beginTransaction();

    // 1. Kunci dan periksa pesanan.
    $query = $pdo->prepare(
        'SELECT id, customer_id, booking_id, status, payment_status
         FROM orders
         WHERE ' . ($byCode ? 'order_code' : 'id') . ' = ?
         FOR UPDATE'
    );

    $query->execute([$byCode ? $orderCode : $orderId]);
    $order = $query->fetch(PDO::FETCH_ASSOC);

    // Customer tidak boleh mengetahui keberadaan pesanan milik orang lain.
    if (
        !$order ||
        ($user['role'] === 'customer' &&
            (int) $order['customer_id'] !== (int) $user['id'])
    ) {
        throw new DomainException('Pesanan tidak ditemukan.');
    }

    $orderId = (int) $order['id'];

    if ($order['status'] === 'cancelled') {
        throw new DomainException('Pesanan sudah dibatalkan.');
    }

    if (
        $order['status'] !== 'awaiting_payment' ||
        $order['payment_status'] !== 'pending'
    ) {
        throw new DomainException(
            'Hanya pesanan yang belum dibayar yang dapat dibatalkan.'
        );
    }

    // 2. Pembayaran yang masih pending dinyatakan gagal.
    $payment = $pdo->prepare(
        "UPDATE payments
         SET status = 'failed'
         WHERE order_id = ? AND status = 'pending'"
    );
    $payment->execute([$orderId]);

    // 3. Batalkan reservasi (membebaskan slot barber).
    if ($order['booking_id'] !== null) {
        $queryBooking = $pdo->prepare(
            'SELECT id, status
             FROM bookings
             WHERE id = ?
             FOR UPDATE'
        );
        $queryBooking->execute([$order['booking_id']]);
        $booking = $queryBooking->fetch(PDO::FETCH_ASSOC);

        if (!$booking || $booking['status'] !== 'pending') {
            throw new DomainException(
                'Reservasi tidak dapat dibatalkan karena sudah diproses.'
            );
        }

        $cancelBooking = $pdo->prepare(
            "UPDATE bookings
             SET status = 'cancelled'
             WHERE id = ? AND status = 'pending'"
        );
        $cancelBooking->execute([$order['booking_id']]);

        if ($cancelBooking->rowCount() !== 1) {
            throw new DomainException('Gagal membatalkan reservasi.');
        }
    }

    // 4. Kembalikan stok produk café (diurutkan agar penguncian konsisten).
    $items = $pdo->prepare(
        "SELECT product_id, SUM(quantity) AS qty
         FROM order_items
         WHERE order_id = ?
           AND item_type = 'cafe_product'
           AND product_id IS NOT NULL
         GROUP BY product_id
         ORDER BY product_id ASC"
    );
    $items->execute([$orderId]);

    $restore = $pdo->prepare(
        'UPDATE cafe_products
         SET stock = stock + ?
         WHERE id = ?'
    );

    $restored = 0;

    foreach ($items->fetchAll(PDO::FETCH_ASSOC) as $item) {
        $restore->execute([(int) $item['qty'], (int) $item['product_id']]);
        $restored += (int) $item['qty'];
    }

    // 5. Perbarui status pesanan.
    $cancelOrder = $pdo->prepare(
        "UPDATE orders
         SET status = 'cancelled',
             payment_status = 'failed'
         WHERE id = ?
           AND status = 'awaiting_payment'
           AND payment_status = 'pending'"
    );
    $cancelOrder->execute([$orderId]);

    if ($cancelOrder->rowCount() !== 1) {
        throw new DomainException('Gagal memperbarui status pesanan.');
    }

    $pdo->commit();

    jsonResponse(200, [
        'ok' => true,
        'message' => 'Pesanan berhasil dibatalkan.',
        'order' => [
            'id' => $orderId,
            'status' => 'cancelled',
            'payment_status' => 'failed',
            'booking_status' => $order['booking_id'] !== null
                ? 'cancelled'
                : null,
            'stock_restored' => $restored
        ]
    ]);
} catch (DomainException $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    jsonResponse(422, [
        'ok' => false,
        'message' => $e->getMessage()
    ]);
} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log($e->getMessage());

    jsonResponse(500, [
        'ok' => false,
        'message' => 'Gagal membatalkan pesanan.'
    ]);
}
