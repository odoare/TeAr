cmake_minimum_required(VERSION 3.22)

# Must be set BEFORE project(): that is where CMake configures the Apple
# toolchain and reads them. Set afterwards, the deployment target is ignored
# outright and the architectures are unreliable, which on an Apple Silicon
# runner silently yields an arm64-only "universal" build.
# 10.13 (not 11.0) so Catalina hosts are not excluded; the arm64 slice is
# clamped up to 11.0 by the toolchain anyway.
if(APPLE)
    set(CMAKE_OSX_DEPLOYMENT_TARGET "10.13" CACHE STRING "Minimum macOS deployment version")
    set(CMAKE_OSX_ARCHITECTURES "arm64;x86_64" CACHE STRING "Target architectures")
endif()

# The version is the git tag's (cmake/Version.cmake), nowhere else.
# juce_add_plugin defaults the plugin version to PROJECT_VERSION, so
# JucePlugin_VersionString (the version stamped into saved states and
# presets) is the tag's number; the top bar shows TEAR_VERSION_DISPLAY.
include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/Version.cmake)
project(TeAr VERSION ${TEAR_VERSION_NUMBER})

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# JUCE, FxmeTools and clap-juce-extensions: sibling clones (../JUCE, ...) or
# pinned commits; sets JUCE_DIR and FXMETOOLS_DIR, adds JUCE and includes
# FxmeTools.cmake (the module, FxmeCore, fxmetools_add_clap()).
include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/Dependencies.cmake)

juce_add_plugin(TeAr
    COMPANY_NAME                "FX-Mechanics"
    PLUGIN_MANUFACTURER_CODE    FXME
    PLUGIN_CODE                 TEAR
    FORMATS                     VST3 AU
    PRODUCT_NAME                "TeAr"
    DESCRIPTION                 "The Text Arpeggiator"
    IS_SYNTH                    TRUE
    NEEDS_MIDI_INPUT            TRUE
    NEEDS_MIDI_OUTPUT           TRUE
    IS_MIDI_EFFECT              FALSE
    EDITOR_WANTS_KEYBOARD_FOCUS TRUE
    VST3_CATEGORIES             "Instrument|Synth"
    BUNDLE_ID                   "com.fx-mechanics.TeAr"
)

# CLAP format through clap-juce-extensions (TeAr_CLAP, built by TeAr_All; see
# fxmetools_add_clap in FxmeTools.cmake). The ID is permanent once released.
# TeAr generates notes and passes its stereo audio through.
fxmetools_add_clap(TeAr
    ID       "com.fx-mechanics.TeAr"
    FEATURES note-effect stereo)

# Images and factory presets share one blob. PresetManager keeps every embedded
# "*_xml" resource whose root tag matches the APVTS state type ("Parameters")
# and ignores everything else, so the images cost it nothing.
file(GLOB TEAR_PRESETS ${CMAKE_CURRENT_SOURCE_DIR}/Source/presets/*.xml)

juce_add_binary_data(TeArBinaryData SOURCES
    Source/assets/logo686.png
    Source/assets/Splash.png
    Source/assets/icon.png
    ${TEAR_PRESETS}
)

# The splash artwork is a few hundred kB, and running LTO over a blob that size
# costs a lot of time and memory for nothing: generated resource data has no
# call graph to optimise across.
set_target_properties(TeArBinaryData PROPERTIES
    INTERPROCEDURAL_OPTIMIZATION OFF)

target_sources(TeAr PRIVATE
    Source/PluginProcessor.cpp
    Source/PluginEditor.cpp
    Source/ArpeggiatorComponent.cpp
    Source/popupWindow.cpp
)

target_include_directories(TeAr PRIVATE Source)

# The version the top bar shows, in a generated header (rewritten only when
# it changes, so a new commit recompiles the editor, not the whole plugin);
# version.txt for the release workflow (the macOS installer's version, and
# the check against the tag).
configure_file(${CMAKE_CURRENT_SOURCE_DIR}/cmake/TeArVersion.h.in
               ${CMAKE_CURRENT_BINARY_DIR}/generated/TeArVersion.h @ONLY)
file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/version.txt "${TEAR_VERSION_NUMBER}\n")
target_include_directories(TeAr PRIVATE ${CMAKE_CURRENT_BINARY_DIR}/generated)

juce_generate_juce_header(TeAr)

target_compile_definitions(TeAr
    PUBLIC
        JUCE_STRICT_REFCOUNTEDPOINTER=1
        JUCE_VST3_CAN_REPLACE_VST2=0
        JUCE_WEB_BROWSER=0
        JUCE_USE_CURL=0
)

target_link_libraries(TeAr
    PRIVATE
        TeArBinaryData
        FxmeTools
        juce_audio_basics
        juce_audio_devices
        juce_audio_formats
        juce_audio_plugin_client
        juce_audio_processors
        juce_audio_processors_headless
        juce_audio_utils
        juce_core
        juce_data_structures
        juce_events
        juce_graphics
        juce_gui_basics
        juce_gui_extra
    PUBLIC
        juce::juce_recommended_config_flags
        juce::juce_recommended_lto_flags
        juce::juce_recommended_warning_flags
)

# ---------------------------------------------------------------------------
# Unit tests for the JUCE-side FxmeTools code (opt-in, off by default). The
# arpeggiator engine is core now: its tests are core/tests in FxmeTools.
# Build with: cmake -DTEAR_BUILD_TESTS=ON ...
# Run with:   ctest --test-dir <build> (or ../FxmeTools/tests/run_tests.sh)
# ---------------------------------------------------------------------------
option(TEAR_BUILD_TESTS "Build FxmeTools unit tests" OFF)
if(TEAR_BUILD_TESTS)
    enable_testing()  # must be in the top-level CMakeLists for CTest to discover tests
    # Out-of-tree source dir: it needs an explicit binary dir.
    add_subdirectory(${FXMETOOLS_DIR}/tests FxmeToolsTests)   # also brings doctest

    # The processor's pattern syntaxes across presets, projects and edits: its
    # sources compiled into a console app (no plugin wrapper), the plugin's macros given.
    juce_add_console_app(TeArStateTests PRODUCT_NAME "TeAr State Tests")
    target_sources(TeArStateTests PRIVATE
        tests/TeArStateTests.cpp
        Source/PluginProcessor.cpp
        Source/PluginEditor.cpp
        Source/ArpeggiatorComponent.cpp
        Source/popupWindow.cpp)
    juce_generate_juce_header(TeArStateTests)
    target_include_directories(TeArStateTests PRIVATE Source ${doctest_SOURCE_DIR}
        ${CMAKE_CURRENT_BINARY_DIR}/generated)
    target_compile_definitions(TeArStateTests PRIVATE
        TEAR_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
        JucePlugin_Name="TeAr"
        JucePlugin_VersionString="${PROJECT_VERSION}"
        JucePlugin_IsSynth=1
        JucePlugin_IsMidiEffect=0
        JucePlugin_WantsMidiInput=1
        JucePlugin_ProducesMidiOutput=1
        JUCE_STANDALONE_APPLICATION=1
        JUCE_STRICT_REFCOUNTEDPOINTER=1
        JUCE_WEB_BROWSER=0
        JUCE_USE_CURL=0)
    target_link_libraries(TeArStateTests PRIVATE
        TeArBinaryData FxmeTools
        juce_audio_basics juce_audio_devices juce_audio_formats juce_audio_processors
        juce_audio_utils juce_core juce_data_structures juce_events juce_graphics juce_gui_basics juce_gui_extra
        juce::juce_recommended_config_flags)
    add_test(NAME TeArStateTests COMMAND TeArStateTests)
endif()
