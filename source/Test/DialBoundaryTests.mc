using Toybox.Test;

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
