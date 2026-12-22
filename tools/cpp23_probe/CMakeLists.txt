add_executable(cpp23_probe cpp23_probe.cpp)

if(BUILD_TESTING)
  add_test(NAME cpp23_probe COMMAND cpp23_probe)
endif()
