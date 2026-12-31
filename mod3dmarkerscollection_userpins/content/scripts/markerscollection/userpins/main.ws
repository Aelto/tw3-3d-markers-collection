@addField(TDMC_Cache)
var userpin_oneliner: TDMCUser_Oneliner;

@wrapMethod(TDMC_Cache)
function initialize() {
  wrappedMethod();

  this.userpin_oneliner = (new TDMCUser_Oneliner in this).prepare(this.local_map_pins);
}

@wrapMethod(TDMC_Cache)
function cacheLocalMapPins() {
  wrappedMethod();

  this.userpin_oneliner.updateMapPinsCache(this.local_map_pins);
  this.userpin_oneliner.lookForCloserMapPin(thePlayer.GetWorldPosition());
}

@wrapMethod(TDMC_Cache)
function onIntervalFast() {
  wrappedMethod();

  this.userpin_oneliner.lookForCloserMapPin(thePlayer.GetWorldPosition());
}

class TDMCUser_Oneliner extends TDMC_OnelinerUnique {
  default tag = "TDMCUser";
  default maximum_distance = 0.f;

  function prepare(out local_map_pins: array<SCommonMapPinInstance>): TDMCUser_Oneliner {
    this.setText("<img src='img://icons/markers/icon_user.png' height='32' width='32' />");
    this.offset = Vector(0, 0, 1.0);

    this.updateMapPinsCache(local_map_pins);
    return this;
  }

  protected function shouldMapPinBeCached(out pin: SCommonMapPinInstance): bool {
    return pin.type == 'User1';
  }
}
