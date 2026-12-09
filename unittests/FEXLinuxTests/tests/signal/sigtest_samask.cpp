#include <catch2/catch_test_macros.hpp>

#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

volatile bool loop = true;
volatile bool last = false;
volatile int count = 0;
volatile int count2 = 0;
volatile bool frame_ok = false;

// OPTIONS
// TESTSIGPROCMASK

#define NUMCOUNT 10
#define SIGN SIGTSTP

void sig_handler(int signum) {
  loop = false;
  printf("Inside handler function\n");

  if (last) {
    printf("Handling last raise\n");
#ifdef __i386__
    // The 32-bit signal frame starts at our return address: pretcode, signum, sigcontext, unused fpstate, extramask.
    // test if it has the sigmask from before the handler, then replace it. Signals 40 and 41 are in the extramask.
    // If volatile isn't used then the compiler can optimize the writes out.
    auto sc = (volatile struct sigcontext*)((char*)__builtin_frame_address(0) + 12);
    auto extramask = (volatile unsigned*)((char*)(sc + 1) + sizeof(struct _fpstate));
    frame_ok = sc->oldmask == 1U << (SIGUSR1 - 1) && *extramask == 1U << (40 - 33);
    sc->oldmask = 1U << (SIGUSR2 - 1);
    *extramask = 1U << (41 - 33);
#endif
    return;
  }

  if (count2 != count) {
    printf("Signal reentering bug\n");
    exit(-1);
  }

  if (count < NUMCOUNT) {
    printf("Nested Raising sig%d, %d of %d times\n", signum, 1 + count, NUMCOUNT);
    count2++;
    raise(signum);
    printf("Nested raise correctly blocked, trying sigprocmask\n");
    sigset_t old;
    // test if sigmask returned by sigprocmask is the one currently active
    sigprocmask(0, 0, &old);
    sigprocmask(SIG_SETMASK, &old, 0);
    printf("sigprocmask worked correctly, should trigger next iteration on signal return\n");
    count++;
  }
}

TEST_CASE("Signals: samask") {
  REQUIRE(signal(SIGN, sig_handler) == 0);

  // test if sigmask blocks during execution as expected
  last = false;
  loop = true;
  while (loop) {
    printf("Inside main loop, raising signal\n");
    raise(SIGN);
    REQUIRE_FALSE(loop);
  }
  last = true;
  loop = true;

  // test if sigmask returned by sigprocmask is the one set by the signal return
  sigset_t old;
  sigprocmask(0, 0, &old);
  sigprocmask(SIG_SETMASK, &old, 0);
  sigaddset(&old, SIGUSR1);
  sigaddset(&old, 40);
  sigprocmask(SIG_SETMASK, &old, 0);

  while (loop) {
    printf("Inside last loop, raising signal\n");
    raise(SIGN);
    REQUIRE_FALSE(loop);
  }

#ifdef __i386__
  // test if the handler found the sigmask in its signal frame, and if the signal return set the sigmask that it put there
  CHECK(frame_ok);
  sigprocmask(0, 0, &old);
  CHECK((sigismember(&old, SIGUSR2) == 1 && sigismember(&old, 41) == 1));
  CHECK((sigismember(&old, SIGUSR1) == 0 && sigismember(&old, 40) == 0));
#endif
}
