# Test: a running function survives 'undef' of its own name

# the name is gone at once, but the running call finishes and returns
fun once {
    undef once;
    assert 0 == (defined once);
    if 1 { say "once is still running"; }
    ret 42;
}
assert 42 == say once();
assert 0 == (defined once);

# all active recursion levels survive an undef by the innermost one
fun depth(n) {
    if n == 0 { undef depth; ret 0; }
    ret depth(n - 1) + 1;
}
assert 3 == say depth(3);

# a running call is not a synonym, so 'syms' must not count it
fun names { ret syms names; }
assert 1 == say names();
