import Toybox.Lang;

module Components {
  // One instance per computation; non-null dependencies must determine its result.
  class Memo2 {
    var first, second, value;
    var hasValue = false;

    function resolve(first, second, owner, compute as Symbol, context) {
      if (matches(first, second)) { return value; }

      var result = owner.method(compute).invoke(context, first, second);
      self.first = first;
      self.second = second;
      value = result;
      hasValue = true;
      return result;
    }

    private

    function matches(first, second) {
      return hasValue && first.equals(self.first) && second.equals(self.second);
    }
  }
}
