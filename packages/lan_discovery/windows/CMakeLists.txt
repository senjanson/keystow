cmake_minimum_required(VERSION 3.14)
set(PROJECT_NAME "lan_discovery")
project(${PROJECT_NAME} LANGUAGES CXX)

cmake_policy(VERSION 3.14...3.25)

# 名字由 Flutter 的 generated_plugins.cmake 决定，不能改
set(PLUGIN_NAME "lan_discovery_plugin")

add_library(${PLUGIN_NAME} SHARED
  "include/lan_discovery/lan_discovery_plugin_c_api.h"
  "lan_discovery_plugin.cpp"
)
apply_standard_settings(${PLUGIN_NAME})
set_target_properties(${PLUGIN_NAME} PROPERTIES CXX_VISIBILITY_PRESET hidden)
target_compile_definitions(${PLUGIN_NAME} PRIVATE FLUTTER_PLUGIN_IMPL)
target_compile_options(${PLUGIN_NAME} PRIVATE /utf-8)
target_include_directories(${PLUGIN_NAME} INTERFACE
  "${CMAKE_CURRENT_SOURCE_DIR}/include")
target_link_libraries(${PLUGIN_NAME} PRIVATE
  flutter flutter_wrapper_plugin dnsapi ws2_32)

set(lan_discovery_bundled_libraries
  ""
  PARENT_SCOPE
)
