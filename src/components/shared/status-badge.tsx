import { Badge } from "@/components/ui/badge";
import { cn } from "@/lib/utils";

export function StatusBadge({
  active,
  activeLabel = "Active",
  inactiveLabel = "Inactive",
}: {
  active: boolean;
  activeLabel?: string;
  inactiveLabel?: string;
}) {
  return (
    <Badge
      variant="outline"
      className={cn(
        "border-transparent font-medium",
        active ? "bg-emerald-50 text-emerald-700" : "bg-muted text-muted-foreground"
      )}
    >
      <span
        className={cn(
          "mr-1 size-1.5 rounded-full",
          active ? "bg-emerald-500" : "bg-slate-400"
        )}
      />
      {active ? activeLabel : inactiveLabel}
    </Badge>
  );
}
