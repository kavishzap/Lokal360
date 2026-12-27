"use client";

import { FormModal } from "@/components/shared/form-modal";
import { OrderStatusBadge } from "@/components/shared/order-status-badge";
import { formatDateTime, formatMUR } from "@/lib/format";
import { isCancelledOrderItem, orderPayment, orderTotal } from "@/lib/orders";
import type { MenuCategory, Order, RestaurantTable, Zone } from "@/types";

export function OrderView({
  order,
  zones,
  tables,
  categories,
  onOpenChange,
}: {
  order: Order | null;
  zones: Zone[];
  tables: RestaurantTable[];
  categories: MenuCategory[];
  onOpenChange: (open: boolean) => void;
}) {
  const payment = order ? orderPayment(order.notes) : null;
  const zone = zones.find((row) => row.id === order?.zoneId);
  const table = tables.find((row) => row.id === order?.tableId);

  return (
    <FormModal
      open={Boolean(order)}
      onOpenChange={onOpenChange}
      title={order?.orderNumber ?? "Order"}
      description="Order items and payment."
      className="sm:max-w-lg"
    >
      {order && payment ? (
        <div className="space-y-4">
          <div className="grid gap-3 sm:grid-cols-2">
            <Detail label="Zone" value={zone?.name ?? "—"} />
            <Detail label="Table" value={table?.name ?? "—"} />
            <Detail label="Customer" value={order.customerName || "—"} />
            <Detail label="Phone" value={order.customerPhone || "—"} />
            <div>
              <p className="text-xs text-muted-foreground">Status</p>
              <div className="mt-1">
                <OrderStatusBadge status={order.status} />
              </div>
            </div>
            <Detail label="Created" value={formatDateTime(order.createdAt)} />
          </div>

          <div className="space-y-2">
            {order.items.map((item) => {
              const cancelled = isCancelledOrderItem(item);
              const category = categories.find((row) => row.id === item.categoryId);
              return (
                <div
                  key={item.id}
                  className={`flex items-start justify-between gap-3 rounded-lg border px-3 py-2 ${cancelled ? "opacity-60" : ""}`}
                >
                  <div className="min-w-0">
                    <p className={`truncate text-sm font-medium ${cancelled ? "line-through" : ""}`}>{item.name}</p>
                    <p className="text-xs text-muted-foreground">
                      {item.quantity} × {formatMUR(item.unitPrice)}
                      {category ? ` · ${category.name}` : ""}
                    </p>
                  </div>
                  <p className="text-sm font-medium">{cancelled ? "—" : formatMUR(item.quantity * item.unitPrice)}</p>
                </div>
              );
            })}
            <p className="text-right text-sm font-semibold">Total {formatMUR(orderTotal(order))}</p>
          </div>

          <div className="rounded-lg border px-3 py-2">
            <p className="text-xs text-muted-foreground">Payment</p>
            <p className="mt-1 text-sm font-medium capitalize">{payment.recorded ? payment.method || "Recorded" : "Not recorded"}</p>
            {payment.lines.length > 1
              ? payment.lines.map((line) => (
                  <p key={line} className="text-xs text-muted-foreground">
                    {line}
                  </p>
                ))
              : null}
          </div>

          {payment.notes ? (
            <div>
              <p className="text-xs text-muted-foreground">Notes</p>
              <p className="mt-1 text-sm whitespace-pre-wrap">{payment.notes}</p>
            </div>
          ) : null}
        </div>
      ) : null}
    </FormModal>
  );
}

function Detail({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <p className="text-xs text-muted-foreground">{label}</p>
      <p className="mt-1 text-sm font-medium">{value}</p>
    </div>
  );
}
