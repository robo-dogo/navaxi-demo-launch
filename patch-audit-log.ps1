$path = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\app\admin\master-control\audit-log\page.tsx"

$newFile = @'
import Link from "next/link";
import { adminPermissionRoles, auditLogs } from "@/data/adminExpansion";

type AuditLog = {
  id: string;
  time: string;
  timestamp: string;
  actor: string;
  area: string;
  action: string;
  severity: "Info" | "Tracked";
  status: string;
  immutable: boolean;
  details: string;
};

type AdminPermissionRole = {
  role: string;
  access: string;
  lockedAreas: readonly string[];
};

const typedAuditLogs = auditLogs as readonly AuditLog[];
const typedAdminPermissionRoles =
  adminPermissionRoles as readonly AdminPermissionRole[];

const severityClasses: Record<AuditLog["severity"], string> = {
  Info: "bg-blue-100 text-blue-700 border-blue-200",
  Tracked: "bg-green-100 text-green-700 border-green-200",
};

const lockedRoleCount = typedAdminPermissionRoles.filter(
  (role) => role.lockedAreas.length > 0
).length;

export default function AuditLogPage() {
  return (
    <main className="min-h-screen bg-gray-950 px-4 py-8 text-white">
      <div className="mx-auto max-w-7xl">
        <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-blue-300">
              Master Control
            </p>
            <h1 className="text-3xl font-bold">Immutable Admin Activity Log</h1>
            <p className="mt-2 max-w-4xl text-sm text-gray-300">
              Records important admin behavior: sessions, edits, module changes,
              service changes, homepage section changes, property/listing
              updates, HumanAgent actions, permission-sensitive activity, and
              Master Control access.
            </p>
          </div>

          <div className="flex flex-wrap gap-2">
            <Link
              href="/admin/master-control"
              className="rounded-xl border border-white/20 bg-white/10 px-4 py-2 text-sm font-semibold hover:bg-white/20"
            >
              Back to Master Control
            </Link>

            <Link
              href="/admin/modules"
              className="rounded-xl border border-white/20 bg-white/10 px-4 py-2 text-sm font-semibold hover:bg-white/20"
            >
              Modules
            </Link>
          </div>
        </div>

        <section className="mb-6 grid gap-4 md:grid-cols-4">
          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Total Records</p>
            <p className="mt-2 text-3xl font-bold">{typedAuditLogs.length}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Edit Permission</p>
            <p className="mt-2 text-2xl font-bold">Blocked</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Storage Rule</p>
            <p className="mt-2 text-2xl font-bold">Append-only</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Roles With Locks</p>
            <p className="mt-2 text-3xl font-bold">{lockedRoleCount}</p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-yellow-400/30 bg-yellow-400/10 p-5">
          <h2 className="text-lg font-bold text-yellow-200">
            Immutable Log Rule
          </h2>
          <p className="mt-2 text-sm leading-6 text-yellow-100">
            This UI should only display audit records. Later, real database
            records should be written server-side and protected from normal
            admin editing or deletion. Any important admin, service, listing,
            HumanAgent, lead, homepage, permission, or Master Control action
            should create an append-only audit event.
          </p>
        </section>

        <section className="mb-6 rounded-2xl border border-red-400/20 bg-red-400/10 p-5">
          <h2 className="text-xl font-bold text-red-100">
            Permission Lock Reference
          </h2>
          <p className="mt-2 max-w-4xl text-sm leading-6 text-red-100/90">
            These role locks explain why normal admins, HumanAgents, vendors,
            and analysts should not be able to edit immutable logs or reach
            builder-level controls.
          </p>

          <div className="mt-5 grid gap-4 md:grid-cols-2 xl:grid-cols-3">
            {typedAdminPermissionRoles.map((role) => (
              <article
                key={role.role}
                className="rounded-2xl border border-white/10 bg-black/30 p-4"
              >
                <h3 className="font-bold">{role.role}</h3>
                <p className="mt-2 text-sm leading-6 text-gray-300">
                  {role.access}
                </p>

                {role.lockedAreas.length > 0 ? (
                  <ul className="mt-4 space-y-2">
                    {role.lockedAreas.map((area) => (
                      <li
                        key={area}
                        className="rounded-xl bg-red-400/10 px-3 py-2 text-xs text-red-100"
                      >
                        Locked: {area}
                      </li>
                    ))}
                  </ul>
                ) : (
                  <p className="mt-4 rounded-xl bg-emerald-400/10 px-3 py-2 text-xs text-emerald-100">
                    Full builder-level access in current prototype.
                  </p>
                )}
              </article>
            ))}
          </div>
        </section>

        <section className="rounded-2xl border border-white/10 bg-white/10 shadow-sm">
          <div className="border-b border-white/10 p-5">
            <h2 className="text-xl font-bold">Activity Records</h2>
            <p className="mt-1 text-sm text-gray-300">
              Display-only audit trail. These records should become server-side,
              append-only records in the real backend.
            </p>
          </div>

          <div className="divide-y divide-white/10">
            {typedAuditLogs.map((log) => (
              <article key={log.id} className="p-5">
                <div className="flex flex-col gap-3 lg:flex-row lg:items-start lg:justify-between">
                  <div>
                    <div className="flex flex-wrap items-center gap-2">
                      <p className="font-mono text-xs text-gray-400">
                        {log.id}
                      </p>

                      <span
                        className={`rounded-full border px-3 py-1 text-xs font-bold ${
                          severityClasses[log.severity]
                        }`}
                      >
                        {log.severity}
                      </span>

                      {log.immutable && (
                        <span className="rounded-full border border-red-300 bg-red-100 px-3 py-1 text-xs font-bold text-red-700">
                          Immutable
                        </span>
                      )}
                    </div>

                    <h3 className="mt-3 text-xl font-bold">{log.action}</h3>

                    <p className="mt-2 max-w-3xl text-sm leading-6 text-gray-300">
                      {log.details}
                    </p>
                  </div>

                  <div className="rounded-xl bg-black/30 p-4 text-sm">
                    <p className="text-gray-400">Timestamp</p>
                    <p className="font-semibold">{log.timestamp}</p>

                    <p className="mt-3 text-gray-400">Actor</p>
                    <p className="font-semibold">{log.actor}</p>

                    <p className="mt-3 text-gray-400">Area</p>
                    <p className="font-semibold">{log.area}</p>

                    <p className="mt-3 text-gray-400">Status</p>
                    <p className="font-semibold">{log.status}</p>
                  </div>
                </div>
              </article>
            ))}
          </div>
        </section>
      </div>
    </main>
  );
}
'@

Set-Content -Path $path -Value $newFile -Encoding UTF8

Write-Host "Audit Log page patched successfully."