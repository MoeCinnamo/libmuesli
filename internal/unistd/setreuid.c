#include <unistd.h>
#include "syscall/syscall.h"
#include "core/libc.h"

int setreuid(uid_t ruid, uid_t euid)
{
	return __setxid(SYS_setreuid, ruid, euid, 0);
}
