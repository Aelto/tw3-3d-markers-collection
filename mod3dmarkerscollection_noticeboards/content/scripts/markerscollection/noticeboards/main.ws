@addField(TDMC_Cache)
var noticeboard_oneliners: array<TDMCNB_Oneliner>;

@wrapMethod(TDMC_Cache)
function initialize() {
  wrappedMethod();

  this.noticeboard_oneliners.Clear();
  this.noticeboard_oneliners.PushBack((new TDMCNB_Oneliner in this).prepare(
    "icon_noticeboard_read.png",
    'NoticeBoard',
    150.f,
    this.local_map_pins
  ));
  this.noticeboard_oneliners.PushBack((new TDMCNB_Oneliner in this).prepare(
    "icon_noticeboard_unread.png",
    'NoticeBoardFull',
    250.f,
    this.local_map_pins
  ));
}

@wrapMethod(TDMC_Cache)
function cacheLocalMapPins() {
  var k: int;
  wrappedMethod();

  for (k = 0; k < this.noticeboard_oneliners.Size(); k += 1) {
    this.noticeboard_oneliners[k].updateMapPinsCache(this.local_map_pins);
  }
}

@wrapMethod(TDMC_Cache)
function onIntervalFast() {
  var k: int;
  wrappedMethod();

  for (k = 0; k < this.noticeboard_oneliners.Size(); k += 1) {
    this.noticeboard_oneliners[k].lookForCloserMapPin(thePlayer.GetWorldPosition());
  }
}

class TDMCNB_Oneliner extends TDMC_OnelinerUnique {
  default tag = "TDMCNB";

  private var visible_type: name;

  function prepare(
    icon: string,
    visible_type: name,
    maximum_distance: float,
    out local_map_pins: array<SCommonMapPinInstance>
  ): TDMCNB_Oneliner {
    this.visible_type = visible_type;
    this.setText("<img src='img://icons/markers/" + icon + "' height='28' width='28' />");
    this.offset = Vector(0, 0, 1.0);
    this.maximum_distance = maximum_distance;

    this.updateMapPinsCache(local_map_pins);
    return this;
  }

  protected function shouldMapPinBeCached(out pin: SCommonMapPinInstance): bool {
    return pin.visibleType == this.visible_type;
  }

  protected function setPositionIfCloser(
    player_position: Vector,
    out other: SCommonMapPinInstance
  ) {
    if (!other.isDiscovered) return;

    super.setPositionIfCloser(player_position, other);
  }
}
