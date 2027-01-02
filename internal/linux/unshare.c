#define _GNU_SOURCE
#include <sched.h>
#include "syscall/syscall.h"

int unshare(int flags)
{
	return syscall(SYS_unshare, flags);
}
