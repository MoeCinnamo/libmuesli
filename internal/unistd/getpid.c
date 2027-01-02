#include <unistd.h>
#include "syscall/syscall.h"

pid_t getpid(void)
{
	return __syscall(SYS_getpid);
}
