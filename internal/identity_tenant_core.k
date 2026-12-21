namespace identity_tenant_core;
import std;

inline fn valid_tenant_id(t: const u8[:]) -> bool {
    if t.len < 2 || t.len > 32 { return false; }
    for i in t.len {
        let c = t[i];
        let ok = (c >= 97 && c <= 122) || (c >= 48 && c <= 57) || c == 45 || c == 95;
        if !ok { return false; }
    }
    return true;
}
