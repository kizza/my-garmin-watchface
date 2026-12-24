using Toybox.Test;

(:test)
function testLabelsMeasureAndDrawEachChildOnce(logger) {
  Layout.center = new Types.Point(120, 120);
  Layout.fullWidth = 240;
  var hours = new CountingLabelDrawable();
  var minutes = new CountingLabelDrawable();
  var labels = new Components.Labels({
    :identifier => "countingLabels",
    :fonts => [0, 0],
    :datas => [:hours, :minutes],
    :colors => [0, 0],
  });
  labels.childNodes = [hours, minutes];

  labels.draw(null);

  Test.assertEqual(1, hours.stateUpdates);
  Test.assertEqual(1, hours.widthMeasurements);
  Test.assertEqual(1, hours.draws);
  Test.assertEqual(1, minutes.stateUpdates);
  Test.assertEqual(1, minutes.widthMeasurements);
  Test.assertEqual(1, minutes.draws);
  return true;
}

(:test)
function testLabelWidthMemoReusesAndInvalidatesMeasurements(logger) {
  Layout.center = new Types.Point(120, 120);
  var label = new Components.Label({
    :text => "10",
    :font => 0,
    :color => 0,
  });
  var dc = new CountingTextWidthDc();

  label.getWidth(dc);
  label.getWidth(dc);

  Test.assertEqual(1, dc.widthMeasurements);

  label.text = "11";
  label.getWidth(dc);

  Test.assertEqual(2, dc.widthMeasurements);

  label.loadedFont = 1;
  label.getWidth(dc);

  Test.assertEqual(3, dc.widthMeasurements);
  return true;
}

(:test)
function testRightAnchoredLabelKeepsItsRightEdgeAsTextGrows(logger) {
  Layout.center = new Types.Point(120, 120);
  var label = new Components.Label({
    :text => "0",
    :font => 0,
    :color => 0,
    :anchor => Components.RIGHT,
  });
  var dc = new CountingTextWidthDc();

  label.draw(dc as Toybox.Graphics.Dc);
  label.draw(dc as Toybox.Graphics.Dc);

  Test.assertEqual(110, dc.drawnX);
  Test.assertEqual(1, dc.widthMeasurements);

  label.text = "100";
  label.draw(dc as Toybox.Graphics.Dc);

  Test.assertEqual(90, dc.drawnX);
  Test.assertEqual(2, dc.widthMeasurements);
  return true;
}

(:test)
function testMemo2InvokesComputationOnlyWhenDependenciesChange(logger) {
  var memo = new Components.Memo2();
  var measurement = new CountingMeasurement();
  memo.resolve("10", 0, measurement, :measure, null);

  memo.resolve("10", 0, measurement, :measure, null);

  Test.assertEqual(1, measurement.calls);

  memo.resolve("10", 1, measurement, :measure, null);
  memo.resolve("11", 1, measurement, :measure, null);

  Test.assertEqual(3, measurement.calls);
  return true;
}

class CountingMeasurement {
  var calls = 0;

  function measure(context, text, font) {
    calls++;
    return text.length();
  }
}

class CountingLabelDrawable extends Components.Base {
  var stateUpdates = 0;
  var widthMeasurements = 0;
  var draws = 0;

  function initialize() {
    Components.Base.initialize({ :identifier => "countingLabel" });
  }

  function updateState() {
    stateUpdates++;
  }

  function getWidth(dc) {
    widthMeasurements++;
    return 20;
  }

  function draw(dc) {
    draws++;
  }
}

class CountingTextWidthDc {
  var widthMeasurements = 0;
  var drawnX;

  function getTextWidthInPixels(text, font) {
    widthMeasurements++;
    return text.length() * 10;
  }

  function setColor(foreground, background) {
  }

  function drawText(x, y, font, text, justification) {
    drawnX = x;
  }
}
