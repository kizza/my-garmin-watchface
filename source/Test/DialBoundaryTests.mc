using Toybox.Test;

(:test)
function testDistributedBatteryColoursChangeAtEqualIntervals(logger) {
  Layout.center = new Types.Point(120, 120);
  var dial = new Components.Dial({
    :identifier => "battery",
    :data => :batteryPercentage,
    :arcStart => 260,
    :arcEnd => 140,
    :arcRadius => 20,
    :arcThickness => 6,
    :foreground => [Colours.RED, Colours.YELLOW, Colours.BLUE, Colours.AQUA, Colours.GREEN],
    :foregroundBehaviour => Components.DISTRIBUTE,
    :background => 0x666666,
  });

  Data.battery = 0;
  dial.assignArcAttributes();
  Test.assertEqual(Colours.RED, dial.arc.foreground);
  Test.assertEqual(0.0, dial.arc.percentage);

  Data.battery = 19;
  dial.assignArcAttributes();
  Test.assertEqual(Colours.RED, dial.arc.foreground);

  Data.battery = 20;
  dial.assignArcAttributes();
  Test.assertEqual(Colours.YELLOW, dial.arc.foreground);

  Data.battery = 40;
  dial.assignArcAttributes();
  Test.assertEqual(Colours.BLUE, dial.arc.foreground);

  Data.battery = 60;
  dial.assignArcAttributes();
  Test.assertEqual(Colours.AQUA, dial.arc.foreground);

  Data.battery = 80;
  dial.assignArcAttributes();
  Test.assertEqual(Colours.GREEN, dial.arc.foreground);

  Data.battery = 100;
  dial.assignArcAttributes();
  Test.assertEqual(Colours.GREEN, dial.arc.foreground);
  Test.assertEqual(1.0, dial.arc.percentage);
  Test.assertEqual(0x666666, dial.arc.background);
  return true;
}

(:test)
function testStepDialKeepsOverflowColoursAndBackground(logger) {
  Layout.center = new Types.Point(120, 120);
  Data.activityInfo.steps = 150;
  Data.activityInfo.stepGoal = 100;
  var dial = new Components.Dial({
    :identifier => "steps",
    :data => :rawStepsPercentage,
    :arcStart => 225,
    :arcEnd => 135,
    :arcRadius => 120,
    :arcThickness => 8,
    :foreground => [Colours.AQUA, Colours.YELLOW],
    :background => 0x666666,
  });

  dial.assignArcAttributes();

  Test.assertEqual(0.5, dial.arc.percentage);
  Test.assertEqual(Colours.YELLOW, dial.arc.foreground);
  Test.assertEqual(Colours.AQUA, dial.arc.background);
  return true;
}

(:test)
function testFullStepArcHasFixedNoonHash(logger) {
  var dc = new HashRecordingDc();

  drawAHashedArc(dc, 120, 120, 120, 225, 135, 8, 33);

  Test.assertEqual(33, dc.lineCount);
  Test.assert(dc.noonHashSeen);
  return true;
}

(:test)
function testNoonHashKeepsItsAngleUntilTheFillPasses(logger) {
  var beforeNoon = new HashRecordingDc();
  var afterNoon = new HashRecordingDc();
  var segmentSpacing = 270.0 / 32; // 33 fixed hashes across the step arc

  drawAHashedArc(beforeNoon, 120, 120, 120, 360, 135, 8, 17);
  drawAHashedArc(afterNoon, 120, 120, 120, incrementAngle(360, segmentSpacing), 135, 8, 16);

  Test.assert(beforeNoon.noonHashSeen);
  Test.assert(!afterNoon.noonHashSeen);
  Test.assertEqual(beforeNoon.lineCount - 1, afterNoon.lineCount);
  return true;
}

(:test)
function testSingleSegmentDrawsAtRemainderStart(logger) {
  var dc = new HashRecordingDc();

  drawAHashedArc(dc, 120, 120, 120, 90, 103.5, 8, 1); // 13.5 degrees remain at 95% of the step goal

  Test.assertEqual(1, dc.lineCount);
  Test.assertMessage(
    abs(dc.lastEndX - 240) < 0.01 && abs(dc.lastEndY - 120) < 0.01,
    "The hash starts at the unfilled remainder"
  );
  return true;
}

(:test)
function testNoCompleteSegmentDrawsNoHash(logger) {
  var dc = new HashRecordingDc();

  drawAHashedArc(dc, 120, 120, 120, 132.3, 135, 8, 0); // 2.7 degrees remain

  Test.assertEqual(0, dc.lineCount);
  return true;
}

class HashRecordingDc {
  var lineCount = 0;
  var lastEndX;
  var lastEndY;
  var noonHashSeen = false;

  function drawLine(startX, startY, endX, endY) {
    lineCount++;
    lastEndX = endX;
    lastEndY = endY;
    if (abs(endX - 120) < 0.01 && abs(endY) < 0.01) { noonHashSeen = true; }
  }
}
