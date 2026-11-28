#include <stdio.h>
#include <stdlib.h>

#define EXIT_FAILURE 1
#define EXIT_SUCCESS 0

void hello(char *argument) { printf("hello,%s\n", argument); }

int main(int argc, char **argv) {
  if (argc < 2) {
    fprintf(stderr, "not enough args!\n");
    exit(EXIT_FAILURE);
  }

  hello(argv[1]);
  return EXIT_SUCCESS;
}
