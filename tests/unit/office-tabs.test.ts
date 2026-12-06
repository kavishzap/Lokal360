import { describe, expect, it } from "vitest";
import { applyPath, readOfficeTabs, sectionForPath, withoutTab } from "@/lib/office-tabs";

describe("office tabs", () => {
  it("keeps a nested page on the section that opened it", () => {
    expect(sectionForPath("/dashboard")).toBeNull();
    expect(sectionForPath("/dashboard/invoices/new")?.key).toBe("/dashboard/invoices");
    expect(sectionForPath("/dashboard/payroll/employees/emp_1")?.key).toBe("/dashboard/payroll/employees");
  });

  it("opens each section once and remembers the page inside it", () => {
    const opened = applyPath([], "/dashboard/zones");
    const nested = applyPath(opened, "/dashboard/invoices/new");
    expect(nested).toEqual([
      { key: "/dashboard/zones", href: "/dashboard/zones" },
      { key: "/dashboard/invoices", href: "/dashboard/invoices/new" },
    ]);
    expect(applyPath(nested, "/dashboard/invoices")).toEqual([
      { key: "/dashboard/zones", href: "/dashboard/zones" },
      { key: "/dashboard/invoices", href: "/dashboard/invoices" },
    ]);
  });

  it("closes a tab onto the next open page", () => {
    const tabs = [
      { key: "/dashboard/zones", href: "/dashboard/zones" },
      { key: "/dashboard/tables", href: "/dashboard/tables" },
    ];
    expect(withoutTab(tabs, "/dashboard/zones")).toEqual({
      tabs: [{ key: "/dashboard/tables", href: "/dashboard/tables" }],
      next: "/dashboard/tables",
    });
    expect(withoutTab(tabs.slice(0, 1), "/dashboard/zones").next).toBe("/dashboard");
  });

  it("ignores stored tabs that are not sections", () => {
    expect(
      readOfficeTabs([
        { key: "/dashboard/zones", href: "/dashboard/zones" },
        { key: "/dashboard", href: "/dashboard" },
        { key: "/dashboard/zones", href: "/elsewhere" },
      ])
    ).toEqual([{ key: "/dashboard/zones", href: "/dashboard/zones" }]);
  });
});
