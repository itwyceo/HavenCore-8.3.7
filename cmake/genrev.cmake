# 2026 BFA-HavenCore
#
# This file is free software; as a special exception the author gives
# unlimited permission to copy and/or distribute it, with or without
# modifications, as long as this notice is preserved.
#
# This program is distributed in the hope that it will be useful, but
# WITHOUT ANY WARRANTY, to the extent permitted by law; without even the
# implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

if(NOT BUILDDIR)
  # Workaround for funny MSVC behaviour - this segment is only used when using cmake gui
  set(BUILDDIR ${CMAKE_BINARY_DIR})
endif()

# Use the git binary from PATH directly. find_program()/GIT_EXECUTABLE is not
# reliable here: this file is also executed via `cmake -P` (script mode) from
# the build-stage target, where CMakeCache variables are not loaded and
# find_program can resolve a stale/broken portable-git path.
set(_git git)

if(WITHOUT_GIT)
  set(rev_hash "unknown")
  set(rev_date "1970-01-01 00:00:00 +0000")
  set(rev_branch "Archived")
else()
  # Create a revision-string that we can use
  execute_process(
    COMMAND ${_git} describe --long --match init --dirty=+ --abbrev=12
    WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
    OUTPUT_VARIABLE rev_info
    OUTPUT_STRIP_TRAILING_WHITESPACE
    ERROR_QUIET
  )

  # If there is no 'init' tag (or no tags at all), fall back to the current commit hash
  if(NOT rev_info)
    execute_process(
      COMMAND ${_git} rev-parse --short=12 HEAD
      WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
      OUTPUT_VARIABLE rev_info
      OUTPUT_STRIP_TRAILING_WHITESPACE
      ERROR_QUIET
    )
  endif()

  # Also retrieve branch name
  execute_process(
    COMMAND ${_git} rev-parse --abbrev-ref HEAD
    WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
    OUTPUT_VARIABLE rev_branch
    OUTPUT_STRIP_TRAILING_WHITESPACE
    ERROR_QUIET
  )

  # Last minute check - ensure that we have a proper revision
  if(NOT rev_info)
    set(rev_hash "unknown")
    set(rev_branch "Archived")
  else()
    # Extract information required to build a proper versionstring
    string(REGEX REPLACE init-|[0-9]+-g "" rev_hash ${rev_info})
  endif()
endif()

# Stamp the build with the CURRENT compile time so the version string always
# shows the latest date on every build (git commit date is intentionally not
# used for _DATE).
string(TIMESTAMP rev_date "%Y-%m-%d %H:%M:%S")

# Always regenerate revision_data.h so the timestamp is fresh on each build.
# (The old caching guard prevented the header from being rewritten.)
configure_file(
  "${CMAKE_SOURCE_DIR}/revision_data.h.in.cmake"
  "${BUILDDIR}/revision_data.h"
  @ONLY
)
