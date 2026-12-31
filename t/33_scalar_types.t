use strict;
use warnings;

BEGIN { $ENV{'PERL_URI_XSESCAPE'} = 0; }

use Test::More;
use URI::Escape ();
use URI::XSEscape ();

{
    package TestStrObj;
    use overload '""' => sub { $_[0]->{v} }, fallback => 1;
    sub new { bless { v => $_[1] }, $_[0] }
}

{
    package TestTieScalar;
    sub TIESCALAR { bless { v => $_[1] }, $_[0] }
    sub FETCH     { $_[0]->{v} }
}

# --- uri_escape / uri_escape_utf8 ---

my $ascii_obj = TestStrObj->new("a b!c");
is(URI::XSEscape::uri_escape($ascii_obj), URI::Escape::uri_escape($ascii_obj),
    "uri_escape on overloaded ASCII object");
is(URI::XSEscape::uri_escape($ascii_obj, 'a-z'), URI::Escape::uri_escape($ascii_obj, 'a-z'),
    "uri_escape with pattern on overloaded ASCII object");
is(URI::XSEscape::uri_escape_utf8($ascii_obj), URI::Escape::uri_escape_utf8($ascii_obj),
    "uri_escape_utf8 on overloaded ASCII object");

my $lat1 = "caf\xe9 a";
utf8::upgrade($lat1);
my $lat1_obj = TestStrObj->new($lat1);
is(URI::XSEscape::uri_escape($lat1_obj), URI::Escape::uri_escape($lat1_obj),
    "uri_escape on overloaded upgraded Latin-1 object");
is(URI::XSEscape::uri_escape_utf8($lat1_obj), URI::Escape::uri_escape_utf8($lat1_obj),
    "uri_escape_utf8 on overloaded upgraded Latin-1 object");

my $wide_obj = TestStrObj->new("a \x{2603}");
ok(!eval { URI::XSEscape::uri_escape($wide_obj); 1 },
    "uri_escape croaks on overloaded wide-char object");
like($@, qr/^Can't escape \\x\{2603\}, try uri_escape_utf8\(\) instead/,
    "uri_escape croak message matches URI::Escape");
is(URI::XSEscape::uri_escape_utf8($wide_obj), URI::Escape::uri_escape_utf8($wide_obj),
    "uri_escape_utf8 on overloaded wide-char object");

my $aref = [];
is(URI::XSEscape::uri_escape($aref), URI::Escape::uri_escape($aref),
    "uri_escape on plain reference matches URI::Escape");

tie my $t_str, 'TestTieScalar', 'hello world';
is(URI::XSEscape::uri_escape($t_str), URI::Escape::uri_escape($t_str),
    "uri_escape on tied ASCII scalar");

tie my $t_lat1, 'TestTieScalar', $lat1;
is(URI::XSEscape::uri_escape($t_lat1), URI::Escape::uri_escape($t_lat1),
    "uri_escape on tied upgraded Latin-1 scalar");

tie my $t_obj, 'TestTieScalar', $ascii_obj;
is(URI::XSEscape::uri_escape($t_obj), URI::Escape::uri_escape($t_obj),
    "uri_escape on tied scalar returning overloaded object");

tie my $t_undef, 'TestTieScalar', undef;
is(URI::XSEscape::uri_escape($t_undef), undef,
    "uri_escape on tied undef scalar returns undef");

# --- uri_unescape ---

for my $num (0, 123, -42, 3.14) {
    is(URI::XSEscape::uri_unescape($num), URI::Escape::uri_unescape($num),
        "uri_unescape on number $num");
}

my $unesc_obj = TestStrObj->new('a%20b%21');
is(URI::XSEscape::uri_unescape($unesc_obj), URI::Escape::uri_unescape($unesc_obj),
    "uri_unescape on overloaded ASCII object");

is(URI::XSEscape::uri_unescape($aref), URI::Escape::uri_unescape($aref),
    "uri_unescape on plain reference matches URI::Escape");

tie my $t_enc, 'TestTieScalar', 'hello%20world';
is(URI::XSEscape::uri_unescape($t_enc), URI::Escape::uri_unescape($t_enc),
    "uri_unescape on tied ASCII scalar");

tie my $t_uobj, 'TestTieScalar', $unesc_obj;
is(URI::XSEscape::uri_unescape($t_uobj), URI::Escape::uri_unescape($t_uobj),
    "uri_unescape on tied scalar returning overloaded object");

is(URI::XSEscape::uri_unescape($t_undef), undef,
    "uri_unescape on tied undef scalar returns undef");

done_testing;
