@addField(TDMC_Cache)
var stash_oneliner: TDMCStash_Oneliner;

@wrapMethod(TDMC_Cache)
function initialize() {
  wrappedMethod();

  this.stash_oneliner = (new TDMCStash_Oneliner in this).prepare(this.local_map_pins);
}

@wrapMethod(TDMC_Cache)
function cacheLocalMapPins() {
  wrappedMethod();

  this.stash_oneliner.updateMapPinsCache(this.local_map_pins);
  this.stash_oneliner.lookForCloserMapPin(thePlayer.GetWorldPosition());
}

@wrapMethod(TDMC_Cache)
function onIntervalFast() {
  wrappedMethod();

  this.stash_oneliner.lookForCloserMapPin(thePlayer.GetWorldPosition());
}

class TDMCStash_Oneliner extends TDMC_OnelinerUnique {
  default tag = "TDMCStash";

  function prepare(
    out local_map_pins: array<SCommonMapPinInstance>
  ): TDMCStash_Oneliner {
    this.setText("<img src='img://icons/markers/icon_stash.png' height='32' width='32' />");
    this.offset = Vector(0, 0, 1.0);

    this.updateMapPinsCache(local_map_pins);
    return this;
  }

  protected function shouldMapPinBeCached(out pin: SCommonMapPinInstance): bool {
    return pin.type == 'PlayerStash' || pin.type == 'PlayerStashDiscoverable';
  }

  protected function setPositionIfCloser(
    player_position: Vector,
    out other: SCommonMapPinInstance
  ) {
    if (!other.isDiscovered) return;

    super.setPositionIfCloser(player_position, other);
  }
}
