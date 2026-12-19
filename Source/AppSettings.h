/*
  ------------------------------------------------------------------------------
    AppSettings.h

    TeAr's machine-wide settings (one file on disk, shared by every instance
    and every session; see FxmeTools presets/PluginSettings.h for where it
    lives). Holds the GUI size (fxme::ScalableEditor).

    Author: Olivier Doaré, github.com/odoare
  ------------------------------------------------------------------------------
*/

#pragma once

#include <JuceHeader.h>
#include <FxmeTools/presets/PluginSettings.h>

namespace tear
{

inline juce::ApplicationProperties& appProperties()
{
    return fxme::pluginSettings ("TeAr");
}

} // namespace tear
