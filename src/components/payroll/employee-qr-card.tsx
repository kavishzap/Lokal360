"use client";

import { QRCodeSVG } from "qrcode.react";
import { StatusBadge } from "@/components/shared/status-badge";
import { useTranslate } from "@/i18n/use-translate";
import { employeeName, JOB_TYPES } from "@/lib/payroll";
import type { Employee } from "@/types";

export function EmployeeQrCard({
  employee,
  companyName,
}: {
  employee: Employee;
  companyName: string;
}) {
  const { t } = useTranslate();
  const role = JOB_TYPES.find((row) => row.value === employee.jobType)?.label;

  return (
    <article className="flex flex-col items-center rounded-xl border border-border bg-card px-5 py-6 text-center">
      <p className="text-xs font-medium tracking-wide text-muted-foreground uppercase">{companyName}</p>
      <div className="mt-4 rounded-lg bg-white p-3">
        <QRCodeSVG
          value={employee.id}
          size={148}
          level="M"
          bgColor="#ffffff"
          fgColor="#0f172a"
          title={employee.id}
        />
      </div>
      <h2 className="mt-4 text-base font-semibold text-foreground">{employeeName(employee)}</h2>
      <p className="text-sm text-muted-foreground">{employee.employeeNumber}</p>
      <p className="mt-1 text-sm text-foreground">
        {employee.jobTitle}
        {employee.department ? ` · ${employee.department}` : ""}
      </p>
      {role ? <p className="text-xs text-muted-foreground">{t(role)}</p> : null}
      <div className="mt-3">
        <StatusBadge active={employee.isActive} />
      </div>
      <p className="mt-3 max-w-full text-[11px] break-all text-muted-foreground">
        {t("Employee id")}
        <span className="mt-0.5 block font-mono">{employee.id}</span>
      </p>
    </article>
  );
}
