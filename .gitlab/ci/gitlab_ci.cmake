if (NOT DEFINED "ENV{GITLAB_CI}" AND NOT DEFINED "ENV{GITHUB_ACTIONS}")
  message(FATAL_ERROR
    "This script assumes it is being run inside of GitLab-CI or GitHub Actions")
endif ()

# Set up the source and build paths.
if (DEFINED "ENV{GITHUB_ACTIONS}")
  set(CTEST_SOURCE_DIRECTORY "$ENV{GITHUB_WORKSPACE}")
else ()
  set(CTEST_SOURCE_DIRECTORY "$ENV{CI_PROJECT_DIR}")
endif ()
set(CTEST_BINARY_DIRECTORY "${CTEST_SOURCE_DIRECTORY}/build")

if ("$ENV{CMAKE_CONFIGURATION}" STREQUAL "")
  message(FATAL_ERROR
    "The CMAKE_CONFIGURATION environment variable is required to know what "
    "cache initialization file to use.")
endif ()

# Set the build metadata.
set(CTEST_BUILD_NAME "$ENV{CMAKE_CONFIGURATION}")
if (DEFINED "ENV{GITHUB_ACTIONS}")
  set(CTEST_SITE "github-actions")
else ()
  set(CTEST_SITE "gitlab-ci")
endif ()

# Default to Release builds.
if (NOT "$ENV{CMAKE_BUILD_TYPE}" STREQUAL "")
  set(CTEST_BUILD_CONFIGURATION "$ENV{CMAKE_BUILD_TYPE}")
endif ()
if (NOT CTEST_BUILD_CONFIGURATION)
  set(CTEST_BUILD_CONFIGURATION "Release")
endif ()

# Default to using Ninja.
if (NOT "$ENV{CMAKE_GENERATOR}" STREQUAL "")
  set(CTEST_CMAKE_GENERATOR "$ENV{CMAKE_GENERATOR}")
endif ()
if (NOT CTEST_CMAKE_GENERATOR)
  set(CTEST_CMAKE_GENERATOR "Ninja")
endif ()

# Determine the track to submit to.
set(ctest_track "Experimental")
if ("$ENV{GITHUB_EVENT_NAME}" STREQUAL "pull_request")
  set(ctest_track "merge-requests")
elseif ("$ENV{GITHUB_REPOSITORY}" STREQUAL "diatomic/diy")
  if ("$ENV{GITHUB_REF_NAME}" STREQUAL "master")
    set(ctest_track "master")
  endif ()
elseif (NOT "$ENV{CI_MERGE_REQUEST_ID}" STREQUAL "")
  set(ctest_track "merge-requests")
elseif ("$ENV{CI_PROJECT_PATH}" STREQUAL "diatomic/diy")
  if ("$ENV{CI_COMMIT_REF_NAME}" STREQUAL "master")
    set(ctest_track "master")
  endif ()
endif ()

# Report the PR head commit to CDash instead of the merge commit under test.
if ("$ENV{GITHUB_EVENT_NAME}" STREQUAL "pull_request")
  file(READ "$ENV{GITHUB_EVENT_PATH}" github_event)
  string(JSON CTEST_UPDATE_VERSION_OVERRIDE GET "${github_event}" pull_request head sha)
endif ()
