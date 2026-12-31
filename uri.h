#ifndef URI_H_
#define URI_H_

/*
 * Routines to URI encode and decode a string efficiently.
 */

#include "buffer.h"

Buffer* uri_decode(Buffer* src, size_t length,
                   Buffer* tgt);

Buffer* uri_encode(Buffer* src, size_t length,
                   Buffer* tgt);
Buffer* uri_encode_matrix(Buffer* src, size_t length,
                          Buffer* escape,
                          Buffer* tgt);

#endif
