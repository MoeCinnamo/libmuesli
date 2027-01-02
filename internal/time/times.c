#include <sys/times.h>
#include "syscall/syscall.h"

clock_t times(struct tms *tms)
{
	return __syscall(SYS_times, tms);
}
