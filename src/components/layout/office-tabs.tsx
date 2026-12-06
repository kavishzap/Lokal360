"use client";

import { useEffect, useRef } from "react";
import { usePathname, useRouter } from "next/navigation";
import { LayoutDashboard, X } from "lucide-react";
import { useTranslate } from "@/i18n/use-translate";
import { sectionForPath, sectionIcon } from "@/lib/office-tabs";
import { cn } from "@/lib/utils";
import { useTabStore } from "@/store/tab-store";

function TabFace({
  active,
  label,
  icon: Icon,
  closable,
  onSelect,
  onClose,
}: {
  active: boolean;
  label: string;
  icon: typeof LayoutDashboard;
  closable?: boolean;
  onSelect: () => void;
  onClose?: () => void;
}) {
  const { t } = useTranslate();
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (active) ref.current?.scrollIntoView({ inline: "nearest", block: "nearest" });
  }, [active]);

  return (
    <div
      ref={ref}
      className={cn(
        "group flex h-8 shrink-0 items-center rounded-t-lg border px-1",
        active
          ? "border-border border-b-transparent bg-background text-foreground"
          : "border-transparent text-muted-foreground hover:bg-background/70 hover:text-foreground"
      )}
      onAuxClick={(event) => {
        if (event.button !== 1 || !onClose) return;
        event.preventDefault();
        onClose();
      }}
    >
      <button
        type="button"
        role="tab"
        aria-selected={active}
        title={label}
        onClick={onSelect}
        className="flex h-full min-w-0 items-center gap-1.5 rounded-md px-1.5 text-left text-[13px] font-medium"
      >
        <Icon className="size-3.5 shrink-0" />
        <span className="max-w-36 truncate">{label}</span>
      </button>
      {closable && onClose ? (
        <button
          type="button"
          aria-label={`${t("Close tab")}: ${label}`}
          title={t("Close tab")}
          onClick={onClose}
          className={cn(
            "mr-0.5 rounded-sm p-0.5 text-muted-foreground hover:bg-foreground/10 hover:text-foreground",
            active ? "opacity-100" : "opacity-70 group-hover:opacity-100"
          )}
        >
          <X className="size-3" />
        </button>
      ) : (
        <span className="w-1" />
      )}
    </div>
  );
}

export function OfficeTabs() {
  const pathname = usePathname();
  const router = useRouter();
  const { t } = useTranslate();
  const tabs = useTabStore((state) => state.tabs);
  const sync = useTabStore((state) => state.sync);
  const close = useTabStore((state) => state.close);
  const current = sectionForPath(pathname);

  useEffect(() => {
    sync(pathname);
  }, [pathname, sync]);

  return (
    <div className="min-w-0 bg-muted/80">
      <div
        role="tablist"
        aria-label={t("Open pages")}
        className="flex h-10 w-full min-w-0 items-end gap-0.5 overflow-x-auto overflow-y-hidden px-2 [scrollbar-width:thin]"
      >
        <TabFace
          active={!current}
          label={t("Dashboard")}
          icon={LayoutDashboard}
          onSelect={() => router.push("/dashboard")}
        />
        {tabs.map((tab) => {
          const active = current?.key === tab.key;
          return (
            <TabFace
              key={tab.key}
              active={active}
              label={t(sectionLabel(tab.key))}
              icon={sectionIcon(tab.key)}
              closable
              onSelect={() => router.push(tab.href)}
              onClose={() => {
                const next = close(tab.key);
                if (active) router.push(next);
              }}
            />
          );
        })}
      </div>
    </div>
  );
}

function sectionLabel(key: string) {
  return sectionForPath(key)?.label ?? key;
}
