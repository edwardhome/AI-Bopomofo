// Copyright (c) 2026 AI-Bopomofo contributors. MIT License.
#ifndef MCBOPOMOFO_FHOLDREADING_H_
#define MCBOPOMOFO_FHOLDREADING_H_

#include "Mandarin/Mandarin.h"

namespace McBopomofo {
// Inspect the actual engine buffer. A multi-component or alternate-layout
// reading must never be mistaken for an unused standard F preview.
inline bool CanRecoverIsolatedF(const Formosa::Mandarin::BopomofoReadingBuffer& buffer) {
  using namespace Formosa::Mandarin;
  return buffer.keyboardLayout() == BopomofoKeyboardLayout::StandardLayout() &&
         buffer.syllable() == BPMF(BPMF::Q);
}

inline bool ConsumeIsolatedF(Formosa::Mandarin::BopomofoReadingBuffer& buffer) {
  if (!CanRecoverIsolatedF(buffer)) return false;
  buffer.clear();
  return true;
}

inline bool CanStartStandardFChord(const Formosa::Mandarin::BopomofoReadingBuffer& buffer,
                                   char first, char next) {
  using namespace Formosa::Mandarin;
  if (first != 'f' || buffer.keyboardLayout() != BopomofoKeyboardLayout::StandardLayout() ||
      (!buffer.isEmpty() && !CanRecoverIsolatedF(buffer))) return false;
  const auto components = buffer.keyboardLayout()->keyToComponents(next);
  return !(components.size() == 1 && (components.front() == BPMF::I || components.front() == BPMF::UE));
}
}  // namespace McBopomofo
#endif
