find_package(Catch2 3 REQUIRED)
include(Catch)

add_executable(lit_smoke_tests smoke_test.cpp)
target_link_libraries(lit_smoke_tests PRIVATE Catch2::Catch2WithMain)
catch_discover_tests(lit_smoke_tests DISCOVERY_MODE PRE_TEST)
