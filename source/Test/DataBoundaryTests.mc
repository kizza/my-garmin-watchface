using Toybox.Test;

(:test)
function testEmptyStepGoalDoesNotDivideByZero(logger) {
  Data.activityInfo.steps = 0;
  Data.activityInfo.stepGoal = 0;

  var rawStepsPercentage = Data.lookup(:rawStepsPercentage);
  var stepsPercentage = Data.lookup(:stepsPercentage);

  Test.assertEqual(0.0, rawStepsPercentage);
  Test.assertEqual(0.0, stepsPercentage);
  return true;
}

(:test)
function testStepsWellBeyondGoalPreserveLapCount(logger) {
  Data.activityInfo.steps = 100000;
  Data.activityInfo.stepGoal = 100;

  var rawStepsPercentage = Data.lookup(:rawStepsPercentage);
  var stepsPercentage = Data.lookup(:stepsPercentage);

  Test.assertEqual(1000.0, rawStepsPercentage);
  Test.assertEqual(1.0, stepsPercentage);
  return true;
}

(:test)
function testStepLabelsUseCompactThousandsWithoutChangingDialProgress(logger) {
  Data.activityInfo.steps = 5300;
  Data.activityInfo.stepGoal = 4000;

  var steps = Data.lookup(:steps);
  var stepGoal = Data.lookup(:stepsGoal);
  var rawStepsPercentage = Data.lookup(:rawStepsPercentage);

  Test.assertEqual("5.3k", steps);
  Test.assertEqual("4k", stepGoal);
  Test.assertEqual(1.325, rawStepsPercentage);
  return true;
}

(:test)
function testStepLabelsKeepSmallValuesAndRoundToOneDecimal(logger) {
  Data.activityInfo.steps = 999;
  var smallSteps = Data.lookup(:steps);

  Data.activityInfo.steps = 1049;
  var belowHalfway = Data.lookup(:steps);

  Data.activityInfo.steps = 1050;
  var halfway = Data.lookup(:steps);

  Test.assertEqual("999", smallSteps);
  Test.assertEqual("1k", belowHalfway);
  Test.assertEqual("1.1k", halfway);
  return true;
}

(:test)
function testEmptyAndFullBatteryPercentages(logger) {
  Data.battery = 0;
  var emptyBatteryPercentage = Data.lookup(:batteryPercentage);

  Data.battery = 100;
  var fullBatteryPercentage = Data.lookup(:batteryPercentage);

  Test.assertEqual(0.0, emptyBatteryPercentage);
  Test.assertEqual(1.0, fullBatteryPercentage);
  return true;
}

(:test)
function testMidnightAndLastMinuteFormats(logger) {
  Data.time.hours = 0;
  Data.time.minutes = 0;
  Data.time.is24Hour = false;

  Data.format();
  var midnightHours = Data.lookup(:hours);
  var firstMinute = Data.lookup(:minutes);

  Test.assertEqual(12, midnightHours);
  Test.assertEqual("00", firstMinute);

  Data.time.hours = 23;
  Data.time.minutes = 59;
  Data.time.is24Hour = true;

  Data.format();
  var lastHours = Data.lookup(:hours);
  var lastMinute = Data.lookup(:minutes);

  Test.assertEqual(23, lastHours);
  Test.assertEqual("59", lastMinute);
  return true;
}

(:test)
function testMoveBarAtEmptyAndFull(logger) {
  Layout.fullWidth = 240;
  Settings._settings = {
    :moveBarColour => 0x00AAFF,
    :moveBarColourAlmostFull => 0xFF5500,
    :moveBarColourFull => 0xFF0000
  };
  var moveBar = new Components.MoveBar({ :thickness => 6 });

  var emptyColours = moveBar.getSegmentColours(0);
  var fullColours = moveBar.getSegmentColours(5);

  Test.assertEqual(5, emptyColours.size());
  Test.assertEqual(0x00AAFF, emptyColours[0]);
  Test.assertEqual(0xFF0000, fullColours[4]);
  return true;
}
