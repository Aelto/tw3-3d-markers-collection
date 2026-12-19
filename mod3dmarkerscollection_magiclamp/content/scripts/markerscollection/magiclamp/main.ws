@addField(TDMC_Cache)
var magiclamp_oneliner: TDMCML_Oneliner;

@wrapMethod(TDMC_Cache)
function initialize() {
  wrappedMethod();

  this.magiclamp_oneliner = (new TDMCML_Oneliner in this).prepare(this.local_map_pins);
}

@wrapMethod(TDMC_Cache)
function cacheLocalMapPins() {
  wrappedMethod();

  this.magiclamp_oneliner.updateMapPinsCache(this.local_map_pins);
  this.magiclamp_oneliner.lookForCloserMapPin(thePlayer.GetWorldPosition());
}

@wrapMethod(TDMC_Cache)
function onIntervalFast() {
  wrappedMethod();

  this.magiclamp_oneliner.lookForCloserMapPin(thePlayer.GetWorldPosition());
}

class TDMCML_Oneliner extends TDMC_OnelinerUnique {
  default tag = "TDMCML";

  function prepare(
    out local_map_pins: array<SCommonMapPinInstance>
  ): TDMCML_Oneliner {
    this.setText("<img src='img://icons/markers/icon_magic_lamp.png' height='32' width='32' />");
    this.offset = Vector(0, 0, 1.0);

    this.updateMapPinsCache(local_map_pins);
    return this;
  }

  protected function shouldMapPinBeCached(out pin: SCommonMapPinInstance): bool {
    return pin.type == 'MagicLamp';
  }

  protected function setPositionIfCloser(
    player_position: Vector,
    out other: SCommonMapPinInstance
  ) {
    if (!other.isDiscovered) return;

    super.setPositionIfCloser(player_position, other);
  }
}
