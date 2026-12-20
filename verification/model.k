import std;
import identity_tenant from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let actors = ["t1", "t2", "X"];
    for ai in 3 {
        for act in 2 {
            for aud in 2 {
                for wr in 2 {
                    let r = identity_tenant::bind_tenant(actors[ai], "t1", act == 1, aud == 1, wr == 1);
                    let valid_id = ai < 2;
                    let same = ai == 0;
                    let exp = valid_id && act == 1 && (same || (aud == 1 && wr == 0));
                    let post = if exp {
                        r.rc == 0 && r.isolated == same && r.audit_mode == (!same)
                    } else {
                        r.rc != 0 && !r.audit_mode
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
