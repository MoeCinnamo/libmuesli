#include <sched.h>
#include <errno.h>
#include "syscall/syscall.h"

int sched_getscheduler(pid_t pid)
{
	return __syscall_ret(-ENOSYS);
}
