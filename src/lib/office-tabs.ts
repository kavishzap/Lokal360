import { LayoutDashboard, type LucideIcon } from "lucide-react";
import { NAV_SECTIONS } from "@/lib/nav";

export type OfficeTab = {
  key: string;
  href: string;
};

type Section = {
  href: string;
  label: string;
  icon: LucideIcon;
};

const SECTIONS: Section[] = NAV_SECTIONS.flatMap((section) => {
  if (section.children?.length) {
    return section.children
      .filter((child) => !child.locked)
      .map((child) => ({ href: child.href, label: child.label, icon: child.icon }));
  }
  if (section.href && section.href !== "/dashboard") {
    return [{ href: section.href, label: section.label, icon: section.icon }];
  }
  return [];
}).sort((a, b) => b.href.length - a.href.length);

export function sectionForPath(pathname: string) {
  const match = SECTIONS.find(
    (section) => pathname === section.href || pathname.startsWith(`${section.href}/`)
  );
  return match ? { key: match.href, label: match.label } : null;
}

export function sectionIcon(key: string) {
  return SECTIONS.find((section) => section.href === key)?.icon ?? LayoutDashboard;
}

export function applyPath(tabs: OfficeTab[], pathname: string) {
  const section = sectionForPath(pathname);
  if (!section) return tabs;
  const index = tabs.findIndex((tab) => tab.key === section.key);
  if (index === -1) return [...tabs, { key: section.key, href: pathname }];
  if (tabs[index].href === pathname) return tabs;
  return tabs.map((tab, item) => (item === index ? { ...tab, href: pathname } : tab));
}

export function withoutTab(tabs: OfficeTab[], key: string) {
  const index = tabs.findIndex((tab) => tab.key === key);
  if (index === -1) return { tabs, next: "/dashboard" };
  const next = tabs[index + 1]?.href ?? tabs[index - 1]?.href ?? "/dashboard";
  return { tabs: tabs.filter((tab) => tab.key !== key), next };
}

export function readOfficeTabs(value: unknown): OfficeTab[] {
  if (!Array.isArray(value)) return [];
  const allowed = new Set(SECTIONS.map((section) => section.href));
  const seen = new Set<string>();
  const tabs: OfficeTab[] = [];
  for (const item of value) {
    if (!item || typeof item !== "object") continue;
    const key = "key" in item && typeof item.key === "string" ? item.key : "";
    const href = "href" in item && typeof item.href === "string" ? item.href : "";
    if (!allowed.has(key) || seen.has(key)) continue;
    if (href !== key && !href.startsWith(`${key}/`)) continue;
    seen.add(key);
    tabs.push({ key, href });
  }
  return tabs;
}
