#include <unistd.h>
#include "syscall/syscall.h"

void sync(void)
{
	__syscall(SYS_sync);
}
