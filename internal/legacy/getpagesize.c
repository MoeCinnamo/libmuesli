#define _GNU_SOURCE
#include <unistd.h>
#include "core/libc.h"

int getpagesize(void)
{
	return PAGE_SIZE;
}
