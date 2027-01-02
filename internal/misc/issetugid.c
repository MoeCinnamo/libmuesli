#define _BSD_SOURCE
#include <unistd.h>
#include "core/libc.h"

int issetugid(void)
{
	return libc.secure;
}
