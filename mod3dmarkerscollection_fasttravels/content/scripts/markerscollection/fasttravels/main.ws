@addField(TDMC_Cache)
var fasttravel_oneliners: array<TDMCFT_Oneliner>;

@wrapMethod(TDMC_Cache)
function initialize() {
  var local_map_pins: array<SCommonMapPinInstance>;
  wrappedMethod();

  local_map_pins = theGame
      .GetCommonMapManager()
      .GetMapPinInstances(theGame.GetWorld().GetPath());

  this.fasttravel_oneliners.Clear();
  this.fasttravel_oneliners.PushBack((new TDMCFT_Oneliner in this).prepare("icon_signpost.png", 'RoadSign', false, local_map_pins));
  this.fasttravel_oneliners.PushBack((new TDMCFT_Oneliner in this).prepare("icon_harbour.png", 'Harbor', true, local_map_pins));
}

@wrapMethod(TDMC_Cache)
function cacheLocalMapPins() {
  var k: int;
  wrappedMethod();

  for (k = 0; k < this.fasttravel_oneliners.Size(); k += 1) {
    this.fasttravel_oneliners[k].updateMapPinsCache(this.local_map_pins);
  }
}

@wrapMethod(TDMC_Cache)
function onIntervalFast() {
  var k: int;
  wrappedMethod();

  for (k = 0; k < this.fasttravel_oneliners.Size(); k += 1) {
    this.fasttravel_oneliners[k].lookForCloserMapPin(thePlayer.GetWorldPosition());
  }
}

class TDMCFT_Oneliner extends TDMC_OnelinerUnique {
  default tag = "TDMCFT";
  default maximum_distance = 250.0f;

  private var visible_type: name;
  private var using_boat: bool;

  function prepare(
    icon: string,
    visible_type: name,
    using_boat: bool,
    out local_map_pins: array<SCommonMapPinInstance>
  ): TDMCFT_Oneliner {
    this.visible_type = visible_type;
    this.using_boat = using_boat;
    this.setText("<img src='img://icons/markers/" + icon + "' height='32' width='32' />");
    this.offset = Vector(0, 0, 1.0);

    this.updateMapPinsCache(local_map_pins);
    return this;
  }

  function getVisible(player_position: Vector): bool {
    return super.getVisible(player_position)
        && thePlayer.IsUsingBoat() == this.using_boat;
  }

  protected function shouldMapPinBeCached(out pin: SCommonMapPinInstance): bool {
    return pin.type == this.visible_type;
  }
}
