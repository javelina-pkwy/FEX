#include <catch2/catch_test_macros.hpp>

#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <ucontext.h>
#include <unistd.h>

volatile bool loop = false;
volatile bool inhandler = false;
volatile bool frame_ok = false;

#define SIGN SIGTSTP

void sig_handler(int signum, siginfo_t* info, void* context) {
  loop = false;
  printf("Inside handler function\n");
  if (inhandler) {
    printf("Signal reentering bug\n");
    exit(-1);
  }
  inhandler = true;
  raise(signum);

  auto uctx = (ucontext_t*)context;
  // The frame holds the mask from before the handler
  frame_ok = sigismember(&uctx->uc_sigmask, SIGUSR1) == 1 && sigismember(&uctx->uc_sigmask, signum) == 0;
  sigfillset(&uctx->uc_sigmask);
}

TEST_CASE("Signals: sigmask") {
  struct sigaction act = {0};

  act.sa_flags = SA_SIGINFO;
  act.sa_sigaction = &sig_handler;
  REQUIRE(sigaction(SIGN, &act, NULL) == 0);

  // Block a signal so the handler can find it in the frame
  sigset_t blocked;
  sigemptyset(&blocked);
  sigaddset(&blocked, SIGUSR1);
  REQUIRE(sigprocmask(SIG_BLOCK, &blocked, NULL) == 0);

  loop = true;
  while (loop) {
    printf("Inside main loop, raising signal\n");
    raise(SIGN);

    // Ensure the signal got indeed raised
    REQUIRE_FALSE(loop);
  }
  CHECK(frame_ok);

  // The mask is the one the handler left in the frame, except SIGKILL and SIGSTOP which can't be blocked
  sigset_t current;
  sigprocmask(0, NULL, &current);
  CHECK(sigismember(&current, SIGN) == 1);
  CHECK(sigismember(&current, SIGKILL) == 0);
  CHECK(sigismember(&current, SIGSTOP) == 0);
}
