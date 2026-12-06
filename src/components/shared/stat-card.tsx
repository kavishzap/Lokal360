"use client";

import type { LucideIcon } from "lucide-react";
import { useTranslate } from "@/i18n/use-translate";
import { Card } from "@/components/ui/card";
import { cn } from "@/lib/utils";

export function StatCard({
  title,
  value,
  hint,
  icon: Icon,
  tone = "blue",
}: {
  title: string;
  value: string | number;
  hint?: string;
  icon: LucideIcon;
  tone?: "blue" | "green" | "amber" | "red" | "slate";
}) {
  const { t } = useTranslate();
  const tones = {
    blue: "bg-blue-50 text-blue-700",
    green: "bg-emerald-50 text-emerald-700",
    amber: "bg-amber-50 text-amber-700",
    red: "bg-red-50 text-red-700",
    slate: "bg-muted text-foreground",
  };

  return (
    <Card className="gap-0 py-4 ring-border">
      <div className="flex items-start justify-between px-4">
        <div>
          <p className="text-xs font-medium tracking-wide text-muted-foreground uppercase">{t(title)}</p>
          <p className="mt-2 text-2xl font-semibold tracking-tight text-foreground">{value}</p>
          {hint ? <p className="mt-1 text-xs text-muted-foreground">{t(hint)}</p> : null}
        </div>
        <div className={cn("flex size-10 items-center justify-center rounded-xl", tones[tone])}>
          <Icon className="size-5" />
        </div>
      </div>
    </Card>
  );
}
