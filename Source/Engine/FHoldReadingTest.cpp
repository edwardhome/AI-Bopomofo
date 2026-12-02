// Copyright (c) 2026 AI-Bopomofo contributors. MIT License.
#include "FHoldReading.h"
#include "gtest/gtest.h"

using namespace Formosa::Mandarin;
namespace McBopomofo {
TEST(FHoldReadingTest, RecoveredReadingCanStartAnotherFreshGesture) {
  BopomofoReadingBuffer buffer(BopomofoKeyboardLayout::StandardLayout());
  ASSERT_TRUE(buffer.combineKey('f'));
  ASSERT_TRUE(CanRecoverIsolatedF(buffer));
  // Pending and empty hold only inspect the original engine reading.
  EXPECT_TRUE(CanStartStandardFChord(buffer, 'f', 'r'));
  EXPECT_EQ(buffer.composedString(), "ㄑ");
  ASSERT_TRUE(ConsumeIsolatedF(buffer));
  EXPECT_TRUE(buffer.isEmpty());
  ASSERT_TRUE(buffer.combineKey('f'));
  EXPECT_TRUE(CanRecoverIsolatedF(buffer));
  EXPECT_TRUE(ConsumeIsolatedF(buffer));
  EXPECT_FALSE(ConsumeIsolatedF(buffer));
}

TEST(FHoldReadingTest, IncompletePhoneticsAreNeverConsumed) {
  for (const auto& keys : {"fu", "fm", "1", "f3", "j"}) {
    BopomofoReadingBuffer buffer(BopomofoKeyboardLayout::StandardLayout());
    for (const char* p = keys; *p; ++p) buffer.combineKey(*p);
    const auto original = buffer.composedString();
    EXPECT_FALSE(CanRecoverIsolatedF(buffer)) << keys;
    EXPECT_FALSE(ConsumeIsolatedF(buffer)) << keys;
    EXPECT_EQ(buffer.composedString(), original);
  }
}

TEST(FHoldReadingTest, ActualLayoutKeepsQiQuAndRejectsAlternateLayouts) {
  BopomofoReadingBuffer buffer(BopomofoKeyboardLayout::StandardLayout());
  for (char key : {'u', 'm'}) {
    EXPECT_FALSE(CanStartStandardFChord(buffer, 'f', key));
    auto copy = buffer;
    copy.combineKey('f'); copy.combineKey(key);
    EXPECT_EQ(copy.composedString(), key == 'u' ? "ㄑㄧ" : "ㄑㄩ");
  }
  for (char key : {'r', 'j', '2', ' ', '\x1b'}) EXPECT_TRUE(CanStartStandardFChord(buffer, 'f', key));
  EXPECT_TRUE(buffer.isEmpty());
  for (const auto* layout : {BopomofoKeyboardLayout::ETenLayout(), BopomofoKeyboardLayout::HsuLayout(),
                            BopomofoKeyboardLayout::HanyuPinyinLayout()}) {
    BopomofoReadingBuffer alternate(layout);
    EXPECT_FALSE(CanStartStandardFChord(alternate, 'f', 'r'));
    EXPECT_FALSE(CanRecoverIsolatedF(alternate));
  }
}
}  // namespace McBopomofo
