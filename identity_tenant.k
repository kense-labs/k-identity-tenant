namespace identity_tenant;
import std;
import .internal.identity_tenant_core;

struct TenantContext {
    ok:         bool = false,
    rc:         i64  = 0,
    isolated:   bool = true,
    audit_mode: bool = false,
}

inline fn tenant_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_tenant_identifier"; }
    if rc == 2 { return "tenant_suspended"; }
    if rc == 3 { return "cross_tenant_access_denied"; }
    return "unknown_tenant_error";
}

inline fn bind_tenant(
    actor_tenant:   const u8[:],
    target_tenant:  const u8[:],
    target_active:  bool,
    is_sys_auditor: bool,
    write_op:       bool,
) -> TenantContext {
    if !identity_tenant_core::valid_tenant_id(actor_tenant) || !identity_tenant_core::valid_tenant_id(target_tenant) {
        return TenantContext { ok: false, rc: 1, isolated: true, audit_mode: false };
    }
    if !target_active {
        return TenantContext { ok: false, rc: 2, isolated: true, audit_mode: false };
    }
    let audit_bypass = is_sys_auditor && !write_op;
    if actor_tenant != target_tenant && !audit_bypass {
        return TenantContext { ok: false, rc: 3, isolated: true, audit_mode: false };
    }
    return TenantContext {
        ok:         true,
        rc:         0,
        isolated:   actor_tenant == target_tenant,
        audit_mode: actor_tenant != target_tenant && audit_bypass,
    };
}
