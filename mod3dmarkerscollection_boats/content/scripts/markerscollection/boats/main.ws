@addField(TDMC_Cache)
var boat_oneliner: TDMCBoat_Oneliner;

@wrapMethod(TDMC_Cache)
function initialize() {
  wrappedMethod();

  this.boat_oneliner = (new TDMCBoat_Oneliner in this).prepare(this.local_map_pins);
}

@wrapMethod(TDMC_Cache)
function cacheLocalMapPins() {
  wrappedMethod();

  this.boat_oneliner.updateMapPinsCache(this.local_map_pins);
}

@wrapMethod(TDMC_Cache)
function onIntervalFast() {
  wrappedMethod();

  this.boat_oneliner.lookForCloserMapPin(thePlayer.GetWorldPosition());
}

class TDMCBoat_Oneliner extends TDMC_OnelinerUnique {
  default tag = "TDMCBoat";

  function prepare(
    out local_map_pins: array<SCommonMapPinInstance>
  ): TDMCBoat_Oneliner {
    this.setText("<img src='img://icons/markers/icon_boat.png' height='32' width='32' />");
    this.offset = Vector(0, 0, 1.0);

    this.updateMapPinsCache(local_map_pins);
    return this;
  }

  function getVisible(player_position: Vector): bool {
    return super.getVisible(player_position)
        && !thePlayer.IsOnBoat()
        && !thePlayer.IsSailing();
  }

  protected function shouldMapPinBeCached(out pin: SCommonMapPinInstance): bool {
    return pin.type == 'Boat';
  }
}
