#!perl -T
use strict;
use warnings;

use Test::More;
use Scalar::Util qw(tainted);
use URI::Escape ();
use URI::XSEscape qw(uri_escape uri_escape_utf8 uri_unescape);

ok(${^TAINT}, 'running under taint mode (-T)');

my $taint_src = defined $ENV{PATH} ? $ENV{PATH} : $^X;
my $taint = substr($taint_src, 0, 0);
ok(tainted($taint), 'taint source is tainted');

my $t_str = $taint . "hello world!";
my $t_up  = $taint . "caf\xe9 ok";
utf8::upgrade($t_up);
my $t_utf8 = $taint . "a \x{2603}";
my $t_enc  = $taint . "hello%20world%21";

# Tainted inputs must produce tainted outputs
ok(tainted(uri_escape($t_str)),        'uri_escape(tainted) stays tainted');
ok(tainted(uri_escape($t_up)),         'uri_escape(tainted upgraded) stays tainted');
ok(tainted(uri_escape($t_str, 'a-z')), 'uri_escape(tainted, clean pat) stays tainted');
ok(tainted(uri_escape_utf8($t_str)),   'uri_escape_utf8(tainted ASCII) stays tainted');
ok(tainted(uri_escape_utf8($t_utf8)),  'uri_escape_utf8(tainted UTF-8) stays tainted');
ok(tainted(uri_unescape($t_enc)),      'uri_unescape(tainted) stays tainted');

my @list = uri_unescape($t_enc, 'clean%20str');
ok(tainted($list[0]),  'uri_unescape list[0] (tainted) stays tainted');
ok(!tainted($list[1]), 'uri_unescape list[1] (clean) stays untainted');

# Via default URI::Escape override
ok(tainted(URI::Escape::uri_escape($t_str)),      'URI::Escape::uri_escape(tainted) stays tainted');
ok(tainted(URI::Escape::uri_escape_utf8($t_str)), 'URI::Escape::uri_escape_utf8(tainted) stays tainted');
ok(tainted(URI::Escape::uri_unescape($t_enc)),    'URI::Escape::uri_unescape(tainted) stays tainted');

# Clean inputs immediately following tainted inputs must remain untainted
ok(!tainted(uri_escape('hello world!')),     'uri_escape(clean) stays untainted');
ok(!tainted(uri_escape_utf8('hello world')), 'uri_escape_utf8(clean) stays untainted');
ok(!tainted(uri_unescape('hello%20world')),  'uri_unescape(clean) stays untainted');

done_testing;
