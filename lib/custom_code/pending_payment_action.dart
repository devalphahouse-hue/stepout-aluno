/// Only unpaid, actionable charges can open the payment flow.
/// In-review/authorized/refunded/unknown provider states must not suggest a new payment.
bool canPayPendingCharge(String? status, String? platformStatus) {
  final platform = (platformStatus ?? '').trim().toUpperCase();
  if (const [
    'CANCELADA',
    'CANCELADO',
    'CANCELLED',
    'CONCLUÍDA',
    'CONCLUIDA',
    'CONCLUÍDO',
    'CONCLUIDO',
    'PAGO',
    'PAGA',
    'PAID',
    'CONFIRMED',
    'RECEIVED',
    'RECEIVED_IN_CASH'
  ].contains(platform)) return false;
  return const [
    '',
    'PENDING',
    'PENDENTE',
    'AGUARDANDO',
    'AWAITING_PAYMENT',
    'OVERDUE',
    'ATRASADO',
    'ATRASADA'
  ].contains((status ?? '').trim().toUpperCase());
}
