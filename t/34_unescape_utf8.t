use strict;
use warnings;

BEGIN { $ENV{'PERL_URI_XSESCAPE'} = 0; }

use Test::More;
use URI::Escape ();
use URI::XSEscape ();

sub check_same {
    my ($in, $desc) = @_;
    my $got  = URI::XSEscape::uri_unescape($in);
    my $want = URI::Escape::uri_unescape($in);
    is($got, $want, "$desc: value matches URI::Escape");
    is(!!utf8::is_utf8($got), !!utf8::is_utf8($want), "$desc: UTF-8 flag matches URI::Escape");
}

# Non-UTF-8 byte string stays non-UTF-8
check_same("%7Cabc%e5", "non-UTF-8 byte string with %e5");

# UTF-8 upgraded ASCII string
my $ascii_up = "abc%20%e5";
utf8::upgrade($ascii_up);
check_same($ascii_up, "UTF-8 upgraded ASCII with %20 and %e5");

# UTF-8 upgraded Latin-1 string
my $latin1_up = "caf\xe9%20%e5";
utf8::upgrade($latin1_up);
check_same($latin1_up, "UTF-8 upgraded Latin-1 with %20 and %e5");

# UTF-8 wide-char string with high-byte escapes
check_same("a\x{2603}%20%e5%C3%A5", "UTF-8 wide-char string with %e5 and %C3%A5");

# UTF-8 strings with truncated / trailing / NUL escapes
check_same("a\x{2603}%",     "UTF-8 wide-char string with trailing %");
check_same("a\x{2603}%4",    "UTF-8 wide-char string with truncated %4");
check_same("a\x{2603}%00b",  "UTF-8 wide-char string with %00");

# UTF-8 strings with no percent escapes
my $latin1_plain = "caf\xe9";
utf8::upgrade($latin1_plain);
check_same($latin1_plain, "UTF-8 upgraded Latin-1 without escapes");
check_same("a\x{2603}",   "UTF-8 wide-char string without escapes");

done_testing;
