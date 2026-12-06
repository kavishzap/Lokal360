"use client";

import type { LucideIcon } from "lucide-react";
import { useTranslate } from "@/i18n/use-translate";
import { Button } from "@/components/ui/button";

export function EmptyState({
  icon: Icon,
  title,
  description,
  actionLabel,
  onAction,
}: {
  icon: LucideIcon;
  title: string;
  description: string;
  actionLabel?: string;
  onAction?: () => void;
}) {
  const { t } = useTranslate();
  return (
    <div className="flex flex-col items-center justify-center rounded-xl border border-dashed border-border bg-card px-6 py-16 text-center">
      <div className="mb-4 flex size-12 items-center justify-center rounded-full bg-muted text-muted-foreground">
        <Icon className="size-6" />
      </div>
      <h3 className="text-base font-semibold text-foreground">{t(title)}</h3>
      <p className="mt-1 max-w-sm text-sm text-muted-foreground">{t(description)}</p>
      {actionLabel && onAction ? (
        <Button className="mt-5 h-9 px-4" onClick={onAction}>
          {t(actionLabel)}
        </Button>
      ) : null}
    </div>
  );
}
