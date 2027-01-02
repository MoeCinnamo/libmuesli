#include <unistd.h>
#include "syscall/syscall.h"

pid_t setsid(void)
{
	return syscall(SYS_setsid);
}
