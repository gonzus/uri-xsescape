use strict;
use warnings;

use Test::More;
use URI::Escape;
use URI::XSEscape;

exit main(@ARGV);

sub main {
    test_strings();
    test_edge_cases();

    done_testing;
    return 0;
}

sub test_edge_cases {
    my @cases = (
        [ '%',          '%',          'trailing lone percent' ],
        [ '%A',         '%A',         'truncated percent escape (1 hex digit)' ],
        [ '%4',         '%4',         'truncated percent escape (1 digit)' ],
        [ '%%41',       '%A',         'percent followed by valid escape' ],
        [ '%41%',       'A%',         'valid escape followed by trailing percent' ],
        [ '%41%4',      'A%4',        'valid escape followed by truncated escape' ],
        [ "%\xFF\xFE",  "%\xFF\xFE",  'percent followed by high bytes (>= 0x80)' ],
        [ "%4\xFF",     "%4\xFF",     'percent + hex + high byte' ],
        [ "%\x804",     "%\x804",     'percent + high byte + hex' ],
        [ "a%00b",      "a\0b",       'embedded NUL via %00' ],
    );
    foreach my $case (@cases) {
        my ($in, $expected, $desc) = @$case;
        is(URI::XSEscape::uri_unescape($in), $expected, "unescape: $desc");
    }
}

sub test_strings {
    my @strings = (
        '',
        'hello',
        'gonzo%20%26%20ale',
        '%0a',
        '%0a%0d',
        'I%20said%20this%3a%20you%20%2f%20them%20~%20us%20%26%20me%20_will_%20%22do-it%22%20NOW%21',
    );
    foreach my $string (@strings) {
        my $unescaped = URI::XSEscape::uri_unescape($string);
        my $wanted = URI::Escape::uri_unescape($string);
        is($unescaped, $wanted, "unescaping of string [$string] works");
    }
}
