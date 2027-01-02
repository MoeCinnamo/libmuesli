#include <unistd.h>
#include "syscall/syscall.h"

pid_t getsid(pid_t pid)
{
	return syscall(SYS_getsid, pid);
}
