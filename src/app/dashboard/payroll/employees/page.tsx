"use client";

import { useMemo, useState } from "react";
import { useRouter } from "next/navigation";
import { IdCard, List, Pencil, Printer, Trash2, Users } from "lucide-react";
import { toast } from "sonner";
import { EmployeeCardSheet } from "@/components/payroll/employee-card-print";
import { EmployeeQrCard } from "@/components/payroll/employee-qr-card";
import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { DataTable, type DataTableColumn } from "@/components/shared/data-table";
import { EmptyState } from "@/components/shared/empty-state";
import { PageHeader } from "@/components/shared/page-header";
import { SearchInput } from "@/components/shared/search-input";
import { StatCard } from "@/components/shared/stat-card";
import { StatusBadge } from "@/components/shared/status-badge";
import { Button } from "@/components/ui/button";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { useCreateRequest } from "@/hooks/use-create-request";
import { useTranslate } from "@/i18n/use-translate";
import { formatDate, formatMUR } from "@/lib/format";
import { employeeName, JOB_TYPES } from "@/lib/payroll";
import { useAppStore } from "@/store/app-store";
import type { Employee } from "@/types";

export default function EmployeesPage() {
  const router = useRouter();
  const { t } = useTranslate();
  const employees = useAppStore((state) => state.employees);
  const company = useAppStore((state) => state.company);
  const companyName = company?.name || "B42 Bistro";
  const deleteEmployee = useAppStore((state) => state.deleteEmployee);
  const [query, setQuery] = useState("");
  const [status, setStatus] = useState<string | null>("all");
  const [view, setView] = useState<"list" | "cards">("list");
  const [deleting, setDeleting] = useState<Employee | null>(null);
  const [printing, setPrinting] = useState<Employee[] | null>(null);

  useCreateRequest("employee", () => {
    router.push("/dashboard/payroll/employees/new");
  });

  const filtered = useMemo(() => {
    return [...employees]
      .sort((a, b) => a.employeeNumber.localeCompare(b.employeeNumber))
      .filter((employee) => {
        const hay = `${employee.firstName} ${employee.lastName} ${employee.employeeNumber} ${employee.jobTitle} ${employee.nid}`.toLowerCase();
        const matchesQuery = !query || hay.includes(query.toLowerCase());
        const matchesStatus =
          status === "all" ||
          status == null ||
          (status === "active" && employee.isActive) ||
          (status === "inactive" && !employee.isActive);
        return matchesQuery && matchesStatus && Boolean(employee.id);
      });
  }, [employees, query, status]);

  const wageBill = employees.filter((row) => row.isActive).reduce((sum, row) => sum + row.basicSalary, 0);

  const columns: DataTableColumn<Employee>[] = [
    {
      header: "Employee",
      cell: (employee) => (
        <button
          type="button"
          className="text-left"
          onClick={() => router.push(`/dashboard/payroll/employees/${employee.id}`)}
        >
          <p className="font-medium text-foreground">{employeeName(employee)}</p>
          <p className="text-xs text-muted-foreground">
            {employee.employeeNumber} · {employee.nid || "No NIC"}
          </p>
        </button>
      ),
    },
    {
      header: "Role",
      cell: (employee) => (
        <div>
          <p>{employee.jobTitle}</p>
          <p className="text-xs text-muted-foreground">
            {JOB_TYPES.find((row) => row.value === employee.jobType)?.label} · {employee.department}
          </p>
        </div>
      ),
    },
    { header: "Started", cell: (employee) => formatDate(employee.startDate) },
    { header: "Basic", cell: (employee) => formatMUR(employee.basicSalary) },
    {
      header: "Status",
      cell: (employee) => <StatusBadge active={employee.isActive} />,
    },
    {
      header: "Actions",
      className: "text-right",
      cell: (employee) => (
        <div className="flex justify-end gap-1">
          <Button
            variant="ghost"
            size="icon-sm"
            aria-label={`Edit ${employeeName(employee)}`}
            onClick={() => router.push(`/dashboard/payroll/employees/${employee.id}`)}
          >
            <Pencil />
          </Button>
          <Button variant="ghost" size="icon-sm" onClick={() => setDeleting(employee)}>
            <Trash2 />
          </Button>
        </div>
      ),
    },
  ];

  return (
    <div>
      <PageHeader
        title="Employees"
        description="Personal details, job type, start date and pay-role settings for Mauritian CSG, NSF, PRGF and PAYE."
        actionLabel="Add employee"
        onAction={() => router.push("/dashboard/payroll/employees/new")}
      >
        <div className="flex rounded-lg border bg-card p-0.5">
          <Button
            variant={view === "list" ? "secondary" : "ghost"}
            className="h-9 px-3"
            aria-pressed={view === "list"}
            onClick={() => setView("list")}
          >
            <List />
            {t("List")}
          </Button>
          <Button
            variant={view === "cards" ? "secondary" : "ghost"}
            className="h-9 px-3"
            aria-pressed={view === "cards"}
            onClick={() => setView("cards")}
          >
            <IdCard />
            {t("Cards")}
          </Button>
        </div>
        {view === "cards" ? (
          <Button
            variant="outline"
            className="h-9 px-3"
            disabled={filtered.length === 0}
            onClick={() => setPrinting(filtered)}
          >
            <Printer />
            {t("Print cards")}
          </Button>
        ) : null}
      </PageHeader>

      <div className="mb-6 grid gap-4 sm:grid-cols-3">
        <StatCard title="On payroll" value={employees.filter((row) => row.isActive).length} icon={Users} />
        <StatCard title="Inactive" value={employees.filter((row) => !row.isActive).length} icon={Users} tone="slate" />
        <StatCard title="Monthly basic bill" value={formatMUR(wageBill)} icon={Users} tone="green" />
      </div>

      <div className="mb-4 flex flex-col gap-3 sm:flex-row">
        <SearchInput value={query} onChange={setQuery} placeholder="Search employees..." className="sm:max-w-xs" />
        <Select value={status} onValueChange={setStatus}>
          <SelectTrigger className="h-9 w-full bg-card sm:w-44">
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value="all">All statuses</SelectItem>
            <SelectItem value="active">Active</SelectItem>
            <SelectItem value="inactive">Inactive</SelectItem>
          </SelectContent>
        </Select>
      </div>

      {filtered.length === 0 ? (
        <EmptyState
          icon={Users}
          title="No employees"
          description="Add the first team member to start leave, attendance and payslips."
          actionLabel="Add employee"
          onAction={() => router.push("/dashboard/payroll/employees/new")}
        />
      ) : view === "cards" ? (
        <div>
          <p className="mb-4 text-sm text-muted-foreground">
            {t("Prints at 85 × 55 mm, the standard business card. The front has the name, title and QR code. The back is the company logo.")}
          </p>
          <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
            {filtered.map((employee) => (
              <EmployeeQrCard
                key={employee.id}
                employee={employee}
                companyName={companyName}
                onPrint={() => setPrinting([employee])}
              />
            ))}
          </div>
        </div>
      ) : (
        <DataTable data={filtered} columns={columns} rowKey={(employee) => employee.id} />
      )}

      {printing ? (
        <EmployeeCardSheet
          employees={printing}
          companyName={companyName}
          logo={company?.logo ?? null}
          onDone={() => setPrinting(null)}
        />
      ) : null}

      <ConfirmDialog
        open={Boolean(deleting)}
        onOpenChange={(next) => {
          if (!next) setDeleting(null);
        }}
        title="Delete employee?"
        description="Employees with payslips cannot be deleted. Deactivate the record instead."
        onConfirm={() => {
          if (!deleting) return;
          const result = deleteEmployee(deleting.id);
          if (!result.ok) toast.error(result.error);
          else toast.success("Employee deleted");
          setDeleting(null);
        }}
      />
    </div>
  );
}
