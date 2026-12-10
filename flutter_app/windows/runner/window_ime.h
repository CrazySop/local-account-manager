#ifndef RUNNER_WINDOW_IME_H_
#define RUNNER_WINDOW_IME_H_

#include <windows.h>
#include <imm.h>

// IMM contexts belong to a particular window/thread. Preserve even a
// non-default association; do not change the user's keyboard layout.
class WindowIme {
 public:
  bool SetEnabled(HWND window, bool enabled) {
    if (!window || GetWindowThreadProcessId(window, nullptr) !=
                       GetCurrentThreadId()) {
      return false;
    }
    if (enabled == !disabled_) return true;
    if (!enabled) {
      saved_ = ImmAssociateContext(window, nullptr);
      disabled_ = true;
    } else {
      ImmAssociateContext(window, saved_);
      disabled_ = false;
    }
    HIMC current = ImmGetContext(window);
    const bool matches = current == (enabled ? saved_ : nullptr);
    if (current) ImmReleaseContext(window, current);
    if (enabled) saved_ = nullptr;
    return matches;
  }

 private:
  HIMC saved_ = nullptr;
  bool disabled_ = false;
};

#endif  // RUNNER_WINDOW_IME_H_
