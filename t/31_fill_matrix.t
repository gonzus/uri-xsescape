use strict;
use warnings;

use Test::More;
use XSLoader;

# Load the XS directly without the Perl wrapper to exercise uri_encode_matrix()
# and fill_matrix().
XSLoader::load('URI::XSEscape');

is(URI::XSEscape::uri_escape("abc", ""), "abc",
    "empty escape pattern does not read out of bounds");
is(URI::XSEscape::uri_escape("a\x80b\xFFc", "\x80\xFF"), "a%80b%FFc",
    "high bytes (>= 0x80) in escape pattern");
is(URI::XSEscape::uri_escape("a\x7F\x80\x81\x82b", "\x7F-\x82"), "a%7F%80%81%82b",
    "byte range crossing 0x7F-0x80 boundary");
is(URI::XSEscape::uri_escape("a\x80\x85b", "^\x80-\x85"), "%61\x80\x85%62",
    "negated high-byte range");
is(URI::XSEscape::uri_escape("a-b", "-b"), "a%2D%62",
    "leading dash in escape pattern");
is(URI::XSEscape::uri_escape("a-b", "a-"), "%61%2Db",
    "trailing dash in escape pattern");

done_testing;
