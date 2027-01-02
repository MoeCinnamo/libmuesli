#define _GNU_SOURCE
#include <stdlib.h>
#include "core/libc.h"

char *secure_getenv(const char *name)
{
	return libc.secure ? NULL : getenv(name);
}
