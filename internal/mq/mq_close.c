#include <mqueue.h>
#include "syscall/syscall.h"

int mq_close(mqd_t mqd)
{
	return syscall(SYS_close, mqd);
}
