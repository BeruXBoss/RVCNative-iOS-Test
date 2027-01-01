#include <stdio.h>
#include "rvcn/rvcn.h"

int main(void) {
  rvcn_stream_config config;
  rvcn_stream_config_init(&config);
  if (config.struct_size != sizeof(config)) {
    fputs("rvcn_stream_config_init returned an invalid structure size\n", stderr);
    return 1;
  }
  puts("rvcn_stream_* symbols present (C ABI link smoke test; model files are not included).");
  return 0;
}
