#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
  uint64_t timeout;
  uint8_t modifiers;
  bool touchpad;
  uint64_t touchpad_timeout;
  int64_t touchpad_grace_radius;
} Config;

int config__yesnt(const char *line, const char *pattern, size_t len) {
  if (strncmp(line, pattern, len))
    return 0;

  line += len;
  if (!strncmp(line, "yes", 3) | !strncmp(line, "true", 4))
    return 1;

  if (!strncmp(line, "no", 2) | !strncmp(line, "false", 5))
    return 0;

  return -1;
}

int config__parse(const char *path, Config *config) {
  FILE *fp = fopen(path, "r");
  if (!fp) {
    fprintf(stderr, "failed to open config file %s", path);
    return EXIT_FAILURE;
  }

  char line[256];

  bool in_touchpad_section = false;
  uint64_t timeout = 300;
  uint8_t modifiers = 0b00000000;
  bool touchpad = false;
  uint64_t touchpad_timeout = 500;
  int64_t touchpad_grace_radius = 300;

  while (true) {
    bool empty_line = fgets(line, sizeof(line), fp) == NULL;
    if (empty_line) {
      break;
    }

    if (line[0] == ';')
      continue;

    if (strncmp(line, "[touchpad]", 10) == 0) {
      touchpad = true;
      in_touchpad_section = true;
      continue;
    }

    if (in_touchpad_section && strncmp(line, "timeout=", 8) == 0) {
      sscanf(line + 8, "%lu", &touchpad_timeout);
      continue;
    }
    if (in_touchpad_section && strncmp(line, "grace=", 6) == 0) {
      sscanf(line + 8, "%lu", &touchpad_grace_radius);
      continue;
    }

    if (in_touchpad_section && line[0] == '\n') {
      in_touchpad_section = false;
      continue;
    }

    if (strncmp(line, "timeout=", 8) == 0) {
      sscanf(line + 8, "%lu", &timeout);
      continue;
    }

    char *modifier_names[] = {
        "leftshift=", "rightshift=", "leftctrl=", "rightctrl=",
        "leftmeta=",  "rightmeta=",  "leftalt=",  "rightalt="};
    size_t lens[] = {10, 11, 9, 10, 9, 10, 8, 9};
    for (int i = 0; i < 8; i++) {
      int mod = config__yesnt(line, modifier_names[i], lens[i]);
      if (mod < 0)
        fprintf(stderr, "failed to parse config line %s", line);
      if (mod) {
        modifiers |= (1 << i);
        break;
      }
    }
  }

  config->timeout = timeout;
  config->modifiers = modifiers;
  config->touchpad = touchpad;
  config->touchpad_timeout = touchpad_timeout;
  config->touchpad_grace_radius = touchpad_grace_radius;

  fclose(fp);
  return EXIT_SUCCESS;
}
