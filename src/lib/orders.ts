import type { Order, OrderStatus } from "@/types";

export const ORDER_STATUSES: { value: OrderStatus; label: string }[] = [
  { value: "open", label: "Open" },
  { value: "preparing", label: "Preparing" },
  { value: "served", label: "Served" },
  { value: "completed", label: "Completed" },
  { value: "cancelled", label: "Cancelled" },
];

export function isCancelledOrderItem(item: { name?: string }) {
  return /^\s*cancelled\b/i.test(item.name ?? "");
}

export function soldItems<T extends { name?: string }>(items: T[]) {
  return items.filter((item) => !isCancelledOrderItem(item));
}

export function orderItemCount(order: { items: { name?: string; quantity: number }[] }) {
  return soldItems(order.items).reduce((sum, item) => sum + item.quantity, 0);
}

export function orderTotal(order: { items: { name?: string; quantity: number; unitPrice: number }[] }) {
  return soldItems(order.items).reduce((sum, item) => sum + item.quantity * item.unitPrice, 0);
}

export function orderPayment(notes: string) {
  const lines = notes
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter(Boolean);
  const paymentLines = lines.filter((line) => /^(tendered|paid|payment)\b/i.test(line));
  const method = paymentLines
    .map((line) => line.replace(/^(tendered|paid|payment)\s*[·:\-–]\s*/i, "").trim())
    .filter(Boolean)
    .join(", ");
  return {
    method,
    recorded: paymentLines.length > 0,
    lines: paymentLines,
    notes: lines.filter((line) => !paymentLines.includes(line)).join("\n"),
  };
}

export function nextOrderNumber(orders: Order[]) {
  const max = orders.reduce((current, order) => {
    const match = order.orderNumber.match(/(\d+)$/);
    const value = match ? Number(match[1]) : 0;
    return Math.max(current, value);
  }, 1000);
  return `ORD-${max + 1}`;
}
