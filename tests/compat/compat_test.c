#include <crypt.h>
#include <dlfcn.h>
#include <errno.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define CHECK(condition) do { \
	if (!(condition)) { \
		fprintf(stderr, "compatibility check failed at %s:%d: %s\n", \
			__FILE__, __LINE__, #condition); \
		return 1; \
	} \
} while (0)

static _Thread_local int worker_value;
static struct crypt_data crypt_state;

static void *compat_worker(void *argument)
{
	worker_value = *(const int *)argument;
	return (void *)(intptr_t)(worker_value + 1);
}

int main(int argc, char **argv)
{
	pthread_t thread;
	const int seed = 41;
	void *thread_result = NULL;
	FILE *file;
	char buffer[16] = {0};
	char *copy;
	char *hash;
	struct timespec now;
	void *handle;
	void *symbol;
	const char *loader_error;
	int (*probe)(void);

	CHECK(argc == 2);

	copy = strdup("muesli");
	CHECK(copy != NULL);
	CHECK(strcmp(copy, "muesli") == 0);
	free(copy);

	errno = 0;
	CHECK(strtol("42", NULL, 10) == 42);
	CHECK(errno == 0);

	file = tmpfile();
	CHECK(file != NULL);
	CHECK(fwrite("libc", 1, 4, file) == 4);
	rewind(file);
	CHECK(fread(buffer, 1, 4, file) == 4);
	CHECK(memcmp(buffer, "libc", 4) == 0);
	CHECK(fclose(file) == 0);

	CHECK(clock_gettime(CLOCK_REALTIME, &now) == 0);
	CHECK(now.tv_sec > 0);

	CHECK(pthread_create(&thread, NULL, compat_worker, (void *)&seed) == 0);
	CHECK(pthread_join(thread, &thread_result) == 0);
	CHECK((intptr_t)thread_result == 42);
	CHECK(worker_value == 0);

	hash = crypt("password", "ab");
	CHECK(hash != NULL);
	CHECK(strcmp(hash, "abJnggxhB/yWI") == 0);
	hash = crypt_r("password", "ab", &crypt_state);
	CHECK(hash != NULL);
	CHECK(strcmp(hash, "abJnggxhB/yWI") == 0);

	handle = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
	CHECK(handle != NULL);
	(void)dlerror();
	symbol = dlsym(handle, "muesli_compat_probe");
	loader_error = dlerror();
	CHECK(loader_error == NULL);
	CHECK(symbol != NULL);
	probe = (int (*)(void))symbol;
	CHECK(probe() == 0x4d554553);
	CHECK(dlclose(handle) == 0);

	puts("muesli-compat-ok");
	return 0;
}
