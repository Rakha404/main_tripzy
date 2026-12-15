import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { api, requestData } from '@/lib/api';
import { formatDateTime } from '@/lib/format';
import type { AuditLogItem, PaginatedResult } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { Pagination } from '@/components/shared/Pagination';
import { EmptyState } from '@/components/shared/EmptyState';
import { Badge } from '@/components/ui/badge';
import { Card, CardContent } from '@/components/ui/card';
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';

const AUDIT_ACTIONS = [
  'ROLE_CREATED',
  'ROLE_UPDATED',
  'PERMISSIONS_REPLACED',
  'ROLE_DELETED',
  'ROLE_ASSIGNED',
  'ROLE_REVOKED',
];

export function RbacAuditLogsPage() {
  const [page, setPage] = useState(1);
  const [action, setAction] = useState('ALL');

  const query = useQuery({
    queryKey: ['rbac', 'audit-logs', { page, action }],
    queryFn: () =>
      requestData<PaginatedResult<AuditLogItem>>(
        api.get('/rbac/audit-logs', {
          params: {
            page,
            limit: 15,
            action: action !== 'ALL' ? action : undefined,
          },
        }),
      ),
  });

  return (
    <div className="space-y-6">
      <PageHeader
        title="Audit Log RBAC"
        description="Jejak perubahan role, permission, dan penugasan role oleh Superadmin."
      />

      <Card>
        <CardContent className="flex items-center gap-3 p-4">
          <span className="text-xs font-medium text-muted-foreground">Filter Aksi:</span>
          <Select
            value={action}
            onValueChange={(v) => {
              setAction(v);
              setPage(1);
            }}
          >
            <SelectTrigger className="w-60">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="ALL">Semua Aksi</SelectItem>
              {AUDIT_ACTIONS.map((a) => (
                <SelectItem key={a} value={a}>
                  {a}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </CardContent>
      </Card>

      <Card className="overflow-hidden">
        {query.isLoading ? (
          <div className="p-8 text-center text-sm text-muted-foreground">Memuat audit log...</div>
        ) : !query.data?.items.length ? (
          <EmptyState title="Belum ada audit log" />
        ) : (
          <>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Waktu</TableHead>
                  <TableHead>Aktor</TableHead>
                  <TableHead>Aksi</TableHead>
                  <TableHead>Target</TableHead>
                  <TableHead>Detail Perubahan</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {query.data.items.map((log) => (
                  <TableRow key={log.id}>
                    <TableCell className="whitespace-nowrap text-xs text-muted-foreground">
                      {formatDateTime(log.createdAt)}
                    </TableCell>
                    <TableCell>
                      {log.actor ? (
                        <div>
                          <div className="text-xs font-medium">{log.actor.name}</div>
                          <div className="text-[11px] text-muted-foreground">{log.actor.email}</div>
                        </div>
                      ) : (
                        <span className="text-xs text-muted-foreground">Sistem</span>
                      )}
                    </TableCell>
                    <TableCell>
                      <Badge variant="outline" className="font-mono text-[11px]">
                        {log.action}
                      </Badge>
                    </TableCell>
                    <TableCell className="text-xs">
                      <div className="font-medium">{log.targetType}</div>
                      {log.targetId ? (
                        <div className="font-mono text-[11px] text-muted-foreground">
                          {log.targetId.slice(0, 8)}...
                        </div>
                      ) : null}
                    </TableCell>
                    <TableCell>
                      <pre className="max-w-md overflow-x-auto rounded bg-muted/60 p-2 font-mono text-[11px] text-foreground">
                        {JSON.stringify(log.detail, null, 2)}
                      </pre>
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
            <Pagination meta={query.data.meta} onPageChange={setPage} />
          </>
        )}
      </Card>
    </div>
  );
}
