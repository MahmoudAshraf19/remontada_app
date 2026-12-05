import { useState } from "react";
import { createFileRoute } from "@tanstack/react-router";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { useI18n } from "@/i18n";
import { isSupabaseConfigured } from "@/lib/supabase";
import { fetchVerifications, mutateTableRow } from "@/services/backend";
import type { OwnerVerification } from "@/data/types";
import {
  ConfirmActionDialog,
  DataTable,
  PageHeader,
  StatusBadge,
  type ColumnDef,
} from "@/components/admin/shared-ui";
import { Button } from "@/components/ui/button";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";

export const Route = createFileRoute("/owners")({
  component: OwnersPage,
});

function OwnersPage() {
  const { t, fmt } = useI18n();
  const qc = useQueryClient();
  const enabled = isSupabaseConfigured();
  const [statusFilter, setStatusFilter] = useState("all");
  const [action, setAction] = useState<{
    row: OwnerVerification;
    next: "verified" | "rejected" | "needs_info";
  } | null>(null);

  const verificationsQ = useQuery({
    queryKey: ["verifications"],
    queryFn: fetchVerifications,
    enabled,
  });

  const rows = (verificationsQ.data?.items ?? []).filter(
    (v) => statusFilter === "all" || v.status === statusFilter,
  );

  const columns: ColumnDef<OwnerVerification>[] = [
    {
      id: "owner",
      header: t("Venue Owners"),
      cell: (v) => (
        <div>
          <p className="font-semibold">{v.ownerId}</p>
          <p className="text-xs text-muted-foreground">{v.id}</p>
        </div>
      ),
      csvValue: (v) => v.ownerId,
    },
    {
      id: "status",
      header: t("Status"),
      cell: (v) => <StatusBadge status={v.status} />,
      sortValue: (v) => v.status,
      csvValue: (v) => v.status,
    },
    {
      id: "submitted",
      header: t("Date"),
      cell: (v) => fmt.date(v.submittedAt),
      sortValue: (v) => v.submittedAt,
      csvValue: (v) => v.submittedAt,
    },
    {
      id: "docs",
      header: "Docs",
      cell: (v) => fmt.num(v.documents.length),
    },
    {
      id: "actions",
      header: t("Actions"),
      cell: (v) => (
        <div className="flex gap-1.5">
          <Button
            size="sm"
            variant="outline"
            onClick={() => setAction({ row: v, next: "verified" })}
          >
            {t("Approve")}
          </Button>
          <Button
            size="sm"
            variant="destructive"
            onClick={() => setAction({ row: v, next: "rejected" })}
          >
            {t("Reject")}
          </Button>
        </div>
      ),
    },
  ];

  return (
    <div className="space-y-6">
      <PageHeader title={t("Venue Owners")} />

      <DataTable
        data={rows}
        columns={columns}
        loading={enabled && verificationsQ.isLoading}
        error={verificationsQ.error instanceof Error ? verificationsQ.error.message : null}
        onRetry={() => void verificationsQ.refetch()}
        searchFilter={(v, q) =>
          v.ownerId.toLowerCase().includes(q) || v.id.toLowerCase().includes(q)
        }
        exportFileName="remontada-owner-verifications.csv"
        filtersSlot={
          <Select value={statusFilter} onValueChange={setStatusFilter}>
            <SelectTrigger className="w-40">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="all">{t("All")}</SelectItem>
              <SelectItem value="pending">{t("pending")}</SelectItem>
              <SelectItem value="verified">{t("verified")}</SelectItem>
              <SelectItem value="rejected">{t("rejected")}</SelectItem>
              <SelectItem value="needs_info">{t("needs_info")}</SelectItem>
            </SelectContent>
          </Select>
        }
      />

      <ConfirmActionDialog
        open={Boolean(action)}
        onOpenChange={(o) => !o && setAction(null)}
        title={action?.next === "verified" ? t("Approve") : t("Reject")}
        description={action ? `${action.row.ownerId} (${action.row.id})` : ""}
        destructive={action?.next === "rejected"}
        requireReason={action?.next === "rejected"}
        onConfirm={async (reason) => {
          if (!action) return;
          await mutateTableRow("owner_verifications", "id", action.row.id, {
            status: action.next,
            reason: reason || null,
            reviewed_at: new Date().toISOString(),
          });
          await qc.invalidateQueries({ queryKey: ["verifications"] });
          toast.success(t("Confirm"));
        }}
      />
    </div>
  );
}
