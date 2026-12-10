#include "../windows/runner/window_ime.h"

// Hidden test windows only: no foreground activation, keyboard or mouse input.
int main() {
  HWND parent = CreateWindowW(L"STATIC", nullptr, WS_POPUP, 0, 0, 1, 1,
                              nullptr, nullptr, nullptr, nullptr);
  HWND child = CreateWindowW(L"EDIT", nullptr, WS_CHILD, 0, 0, 1, 1,
                             parent, nullptr, nullptr, nullptr);
  HIMC custom = ImmCreateContext();
  if (!parent || !child || !custom) return 1;
  HIMC previous = ImmAssociateContext(child, custom);
  const auto matches = [child](HIMC expected) {
    HIMC actual = ImmGetContext(child);
    if (actual) ImmReleaseContext(child, actual);
    return actual == expected;
  };
  WindowIme ime;
  const bool ok = matches(custom) && ime.SetEnabled(child, false) &&
                  matches(nullptr) && ime.SetEnabled(child, false) &&
                  ime.SetEnabled(child, true) && matches(custom);
  ImmAssociateContext(child, previous);
  ImmDestroyContext(custom);
  DestroyWindow(parent);
  return ok ? 0 : 2;
}
