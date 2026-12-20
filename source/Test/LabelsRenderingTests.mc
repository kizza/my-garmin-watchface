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
