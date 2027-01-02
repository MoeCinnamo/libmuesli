#include <stdarg.h>
#include <stddef.h>
#include <stdio.h>

// Bridge compiler-rt's glibc fortify calls to the active Muesli stdio.
int compat_coverageVfprintf(FILE *stream, int flag, const char *format,
	va_list ap) __asm__("__vfprintf_chk");

int compat_coverageVfprintf(FILE *stream, int flag, const char *format,
	va_list ap)
{
	(void)flag;
	return vfprintf(stream, format, ap);
}

int compat_coverageVsnprintf(char *buffer, size_t max_length, int flag,
	size_t object_size, const char *format, va_list ap)
	__asm__("__vsnprintf_chk");

int compat_coverageVsnprintf(char *buffer, size_t max_length, int flag,
	size_t object_size, const char *format, va_list ap)
{
	(void)flag;
	if (max_length > object_size)
		max_length = object_size;
	return vsnprintf(buffer, max_length, format, ap);
}
