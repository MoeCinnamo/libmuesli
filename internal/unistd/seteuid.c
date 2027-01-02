#include <unistd.h>
#include "syscall/syscall.h"
#include "core/libc.h"

int seteuid(uid_t euid)
{
	return __setxid(SYS_setresuid, -1, euid, -1);
}
