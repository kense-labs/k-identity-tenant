import std;
import identity_tenant from "..";

fn main() {
    // 01: same-tenant write & cross-tenant read-only system auditor
    let r1 = identity_tenant::bind_tenant("acme", "acme", true, false, true);
    assert(r1.ok && r1.isolated && !r1.audit_mode);
    let r2 = identity_tenant::bind_tenant("sys", "acme", true, true, false);
    assert(r2.ok && !r2.isolated && r2.audit_mode);

    // 02: diagnostics for cross-tenant normal/write, suspended, invalid ID
    let e1 = identity_tenant::bind_tenant("other", "acme", true, false, false);
    assert(!e1.ok && e1.rc == 3 && identity_tenant::tenant_diagnostic(e1.rc) == "cross_tenant_access_denied");
    let e2 = identity_tenant::bind_tenant("sys", "acme", true, true, true);
    assert(!e2.ok && e2.rc == 3);
    let e3 = identity_tenant::bind_tenant("acme", "acme", false, false, false);
    assert(!e3.ok && e3.rc == 2 && identity_tenant::tenant_diagnostic(e3.rc) == "tenant_suspended");
    let e4 = identity_tenant::bind_tenant("BAD!", "acme", true, false, false);
    assert(!e4.ok && e4.rc == 1 && identity_tenant::tenant_diagnostic(e4.rc) == "invalid_tenant_identifier");

    // 03: isolated replay
    let r3 = identity_tenant::bind_tenant("t_01", "t_01", true, false, false);
    assert(r3.ok && r3.isolated);
    print("E2E OK");
}
