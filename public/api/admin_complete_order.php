<?php

declare(strict_types=1);

require_once __DIR__ . '/../../app/bootstrap.php';

// Menandai pesanan café-only (tanpa reservasi barber) sebagai selesai.
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(405, [
        'ok' => false,
        'message' => 'Method tidak diizinkan.'
    ]);
}

requireRole(['admin']);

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

    $query = $pdo->prepare(
        'SELECT id, booking_id, status, payment_status
         FROM orders
         WHERE ' . ($byCode ? 'order_code' : 'id') . ' = ?
         FOR UPDATE'
    );

    $query->execute([$byCode ? $orderCode : $orderId]);
    $order = $query->fetch(PDO::FETCH_ASSOC);

    if (!$order) {
        throw new DomainException('Pesanan tidak ditemukan.');
    }

    $orderId = (int) $order['id'];

    // Pesanan dengan reservasi diselesaikan oleh barber lewat status reservasi.
    if ($order['booking_id'] !== null) {
        throw new DomainException(
            'Pesanan ini memiliki reservasi barber. Penyelesaiannya dilakukan melalui status reservasi.'
        );
    }

    if ($order['status'] === 'completed') {
        throw new DomainException('Pesanan sudah selesai.');
    }

    if ($order['payment_status'] !== 'paid' || $order['status'] !== 'paid') {
        throw new DomainException(
            'Pesanan belum dibayar atau tidak dapat diselesaikan.'
        );
    }

    $update = $pdo->prepare(
        "UPDATE orders
         SET status = 'completed'
         WHERE id = ?
           AND status = 'paid'
           AND payment_status = 'paid'
           AND booking_id IS NULL"
    );

    $update->execute([$orderId]);

    if ($update->rowCount() !== 1) {
        throw new DomainException('Gagal memperbarui status pesanan.');
    }

    $pdo->commit();

    jsonResponse(200, [
        'ok' => true,
        'message' => 'Pesanan ditandai selesai.',
        'order' => [
            'id' => $orderId,
            'status' => 'completed'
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
        'message' => 'Gagal menandai pesanan selesai.'
    ]);
}
