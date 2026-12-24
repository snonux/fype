# Test: integer division by zero is a script error, not a crash (SIGFPE).
# Usage: prove tests/div_zero.t [:: path to fype]     (default: ./fype)
#
# This is not an examples/*.fy script, because a script that stops with an
# error cannot check its own exit status.
use strict;
use warnings;
use Test::More;

my $fype = shift // './fype';

# Run a script and report how the interpreter ended, and what it printed
sub run {
   my ($code) = @_;
   open my $pipe, '-|', $fype, '-e', $code or die "Cannot run $fype: $!";
   my $out = do { local $/; <$pipe> };
   close $pipe;
   return sprintf 'exit %d signal %d: %s', $? >> 8, $? & 127, $out;
}

like run('say 10 / 0;'),
   qr{^exit 1 signal 0: Division by zero: .* line 1 .* near '/'},
   'literal zero divisor';

# The error points at the division, not at the line that set the variable
like run("my zero = 0;\nsay 10 / zero;"),
   qr{^exit 1 signal 0: Division by zero: .* line 2 .* near '/'},
   'variable zero divisor';

# Only a zero integer divisor is an error, all other divisions still work
is run('say 10 / 3;'), "exit 0 signal 0: 3\n", '10 / 3 truncates';
is run('say 0 / 5;'), "exit 0 signal 0: 0\n", 'zero dividend';
is run('say 10.0 / 0;'), "exit 0 signal 0: inf\n", 'double divided by zero';

done_testing;
