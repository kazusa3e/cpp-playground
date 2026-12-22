#include <expected>
#include <print>

namespace {
constexpr auto in_constant_evaluation() -> bool {
  if consteval {
    return true;
  }
  return false;
}

class value_probe {
public:
  constexpr auto get(this const value_probe &self) -> int { return self.value_; }

private:
  int value_{42};
};
} // namespace

static_assert(__cplusplus >= 202302L);
static_assert(std::expected<int, int>{42}.value_or(0) == 42);
static_assert(in_constant_evaluation());
static_assert(value_probe{}.get() == 42);

// NOLINTNEXTLINE(bugprone-exception-escape): An exception should fail the probe.
auto main() -> int {
  if (in_constant_evaluation())
    return 1;

  std::println("C++23 probes passed: expected, if consteval, explicit object parameter, println");
}
