@addField(W3PlayerWitcher)
var TDMC_cache: TDMC_Cache;

class TDMC_Cache {
  //////////////////////////////////////////////////////////////////////////////
  // set of methods that are meant to be @wrapMethod by the other modules,
  // they offer common patterns & timers to reduce code duplication and improve
  // performances thanks to caching.

  public function initialize() {
    this.loadLocalMapPins();
  }
  public function onIntervalFast() {}
  public function onIntervalMedium() {
    this.cacheLocalMapPins();
  }

  //////////////////////////////////////////////////////////////////////////////
  // caching methods, they can be @wrapMethod to be extend and offer more precise
  // caching if needed.

  public function cacheLocalMapPins() {
    this.loadLocalMapPins();
  }

  private var local_map_pins: array<SCommonMapPinInstance>;
  private function loadLocalMapPins() {
    this.local_map_pins = theGame
        .GetCommonMapManager()
        .GetMapPinInstances(theGame.GetWorld().GetPath());
  }

  //////////////////////////////////////////////////////////////////////////////
  // the distance display oneliner logic
  private var distance_display_oneliner: TDMC_OnelinerDistanceDisplay;
  public function getDistanceDisplayOneliner(): TDMC_OnelinerDistanceDisplay {
    if (!this.distance_display_oneliner) {
      this.distance_display_oneliner = new TDMC_OnelinerDistanceDisplay in this;
      this.distance_display_oneliner.current_offset = 1.0;
    }

    return this.distance_display_oneliner;
  }
}

function TDMC_CacheGet(): TDMC_Cache {
  return GetWitcherPlayer().TDMC_cache;
}
