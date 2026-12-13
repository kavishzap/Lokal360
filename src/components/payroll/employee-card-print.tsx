"use client";

import { useEffect, useRef } from "react";
import { createPortal } from "react-dom";
import { QRCodeSVG } from "qrcode.react";
import { employeeName } from "@/lib/payroll";
import type { Employee } from "@/types";

const CARD = "#3C5544";
const INK = "#ffffff";

const PRINT_CSS = `
@page { size: 85mm 55mm; margin: 0; }
html.printing-staff-cards {
  color-scheme: light !important;
  background: ${CARD} !important;
}
.biz-face,
.biz-face p {
  background: ${CARD} !important;
  color: ${INK} !important;
  -webkit-print-color-adjust: exact;
  print-color-adjust: exact;
}
@media print {
  html.printing-staff-cards,
  html.printing-staff-cards body {
    margin: 0 !important;
    background: ${CARD} !important;
    color: ${INK} !important;
    color-scheme: light !important;
  }
  html.printing-staff-cards body > *:not(.employee-card-print) {
    display: none !important;
  }
  html.printing-staff-cards .employee-card-print {
    display: block !important;
    background: ${CARD} !important;
  }
  html.printing-staff-cards .biz-face {
    width: 85mm;
    height: 55mm;
    overflow: hidden;
    background: ${CARD} !important;
    color: ${INK} !important;
    break-after: page;
    page-break-after: always;
    -webkit-print-color-adjust: exact;
    print-color-adjust: exact;
  }
  html.printing-staff-cards .biz-face:last-child {
    break-after: auto;
    page-break-after: auto;
  }
}
`;

export function EmployeeCardSheet({
  employees,
  companyName,
  logo,
  onDone,
}: {
  employees: Employee[];
  companyName: string;
  logo: string | null;
  onDone: () => void;
}) {
  const onDoneRef = useRef(onDone);
  onDoneRef.current = onDone;

  useEffect(() => {
    document.documentElement.classList.add("printing-staff-cards");
    const finish = () => onDoneRef.current();
    window.addEventListener("afterprint", finish);
    const timer = window.setTimeout(() => window.print(), 150);
    return () => {
      document.documentElement.classList.remove("printing-staff-cards");
      window.removeEventListener("afterprint", finish);
      window.clearTimeout(timer);
    };
  }, []);

  return createPortal(
    <div className="employee-card-print">
      <style>{PRINT_CSS}</style>
      {employees.map((employee) => (
        <EmployeeCardFaces key={employee.id} employee={employee} companyName={companyName} logo={logo} />
      ))}
    </div>,
    document.body
  );
}

function EmployeeCardFaces({
  employee,
  companyName,
  logo,
}: {
  employee: Employee;
  companyName: string;
  logo: string | null;
}) {
  return (
    <>
      <section
        className="biz-face"
        style={{
          boxSizing: "border-box",
          display: "flex",
          alignItems: "center",
          justifyContent: "space-between",
          gap: "3mm",
          width: "85mm",
          height: "55mm",
          padding: "4mm 5mm",
          backgroundColor: CARD,
          color: INK,
        }}
      >
        <div style={{ minWidth: 0, flex: 1, backgroundColor: CARD, color: INK }}>
          <p style={{ margin: 0, fontSize: "13pt", fontWeight: 700, lineHeight: 1.15, color: INK, backgroundColor: CARD }}>
            {employeeName(employee)}
          </p>
          <p style={{ margin: "2mm 0 0", fontSize: "8.5pt", lineHeight: 1.3, color: INK, backgroundColor: CARD }}>
            {employee.jobTitle}
          </p>
        </div>
        <div style={{ flexShrink: 0, backgroundColor: CARD, padding: "1mm" }}>
          <QRCodeSVG value={employee.id} size={108} level="M" bgColor={CARD} fgColor={INK} title={employee.id} />
        </div>
      </section>
      <section
        className="biz-face"
        style={{
          boxSizing: "border-box",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          width: "85mm",
          height: "55mm",
          padding: "6mm",
          backgroundColor: CARD,
          color: INK,
        }}
      >
        {logo ? (
          <img src={logo} alt="" style={{ maxWidth: "62mm", maxHeight: "38mm", objectFit: "contain" }} />
        ) : (
          <p style={{ margin: 0, fontSize: "16pt", fontWeight: 700, color: INK, backgroundColor: CARD, textAlign: "center" }}>
            {companyName}
          </p>
        )}
      </section>
    </>
  );
}
